import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../datasource/farmer_local_data_source.dart';
import '../datasource/farmer_remote_data_source.dart';
import '../model/farmer_local_model.dart';

class FarmerSyncService {
  final FarmerLocalDataSource _localDataSource;
  final FarmerRemoteDataSource _remoteDataSource;
  final Connectivity _connectivity;

  FarmerSyncService({
    required FarmerLocalDataSource localDataSource,
    required FarmerRemoteDataSource remoteDataSource,
    Connectivity? connectivity,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _connectivity = connectivity ?? Connectivity();

  // Check if device has internet connection
  Future<bool> hasConnection() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult.contains(ConnectivityResult.mobile) ||
           connectivityResult.contains(ConnectivityResult.wifi) ||
           connectivityResult.contains(ConnectivityResult.ethernet);
  }

  // Sync a single farmer
  Future<SyncResult> syncFarmer(FarmerLocalModel farmer, String userId) async {
    try {
      // Check connection
      if (!await hasConnection()) {
        return SyncResult(
          success: false,
          error: 'No internet connection',
        );
      }

      // Upload image if exists and not uploaded yet
      String? imageUrl;
      if (farmer.image != null && 
          farmer.image!.isNotEmpty && 
          !farmer.image!.startsWith('http')) {
        print('Uploading image for ${farmer.name}: ${farmer.image}');
        final file = File(farmer.image!);
        if (await file.exists()) {
          final uploadResult = await _remoteDataSource.uploadImage(
            file,
            refId: userId,
          );

          final url = uploadResult.fold(
            (failure) => throw Exception(failure.message),
            (url) => url,
          );

          imageUrl = url;
          farmer.imageServerUrl = url;
          farmer.image = url; // Update the image field immediately after upload
          await _localDataSource.updateFarmer(farmer); // Save to Hive immediately
          print('Image uploaded successfully: $imageUrl');
          print('Updated farmer.image to: ${farmer.image} and saved to Hive');
        } else {
          print('Image file does not exist: ${farmer.image}');
        }
      } else {
        print('Skipping image upload for ${farmer.name}: image=${farmer.image}');
      }

      // Prepare data for API
      final data = farmer.toApiJson();
      if (imageUrl != null) {
        data['image'] = imageUrl;
      }
      print('Sending to API with image: ${data['image']}');

      // Add farmer to backend
      final result = await _remoteDataSource.addFarmer(data);

      return await result.fold(
        (failure) async {
          // Mark as failed
          await _localDataSource.markAsFailed(farmer.id, failure.message);
          return SyncResult(
            success: false,
            error: failure.message,
          );
        },
        (farmerModel) async {
          // Mark as synced - use the image URL from server response if available
          final finalImageUrl = imageUrl ?? farmerModel.image;
          print('Syncing farmer ${farmer.name}: uploaded=$imageUrl, server=${farmerModel.image}, final=$finalImageUrl');
          await _localDataSource.markAsSynced(
            farmer.id,
            farmerModel.id,
            serverImageUrl: finalImageUrl,
          );
          return SyncResult(
            success: true,
            serverId: farmerModel.id,
          );
        },
      );
    } catch (e) {
      await _localDataSource.markAsFailed(farmer.id, e.toString());
      return SyncResult(
        success: false,
        error: e.toString(),
      );
    }
  }

  // Sync all pending farmers
  Future<SyncBatchResult> syncAllPending(String userId) async {
    final pendingFarmers = await _localDataSource.getPendingFarmers();
    
    if (pendingFarmers.isEmpty) {
      return SyncBatchResult(
        total: 0,
        synced: 0,
        failed: 0,
        errors: [],
      );
    }

    int synced = 0;
    int failed = 0;
    final errors = <String>[];

    for (final farmer in pendingFarmers) {
      final result = await syncFarmer(farmer, userId);
      if (result.success) {
        synced++;
      } else {
        failed++;
        errors.add('${farmer.name}: ${result.error}');
      }
    }

    return SyncBatchResult(
      total: pendingFarmers.length,
      synced: synced,
      failed: failed,
      errors: errors,
    );
  }

  // Retry failed farmers
  Future<SyncBatchResult> retryFailed(String userId) async {
    final failedFarmers = await _localDataSource.getFailedFarmers();
    
    if (failedFarmers.isEmpty) {
      return SyncBatchResult(
        total: 0,
        synced: 0,
        failed: 0,
        errors: [],
      );
    }

    // Mark all as pending first
    for (final farmer in failedFarmers) {
      await _localDataSource.markAsPending(farmer.id);
    }

    // Then sync them
    return syncAllPending(userId);
  }

  // Fetch farmers from server and merge with local
  Future<void> fetchAndMerge() async {
    try {
      if (!await hasConnection()) {
        print('No internet connection for fetch');
        return;
      }

      print('Fetching farmers from server...');
      final result = await _remoteDataSource.getFarmers();
      
      await result.fold(
        (failure) async {
          // Ignore error, keep local data
          print('Failed to fetch farmers: ${failure.message}');
        },
        (serverFarmers) async {
          print('Fetched ${serverFarmers.length} farmers from server');
          // For each server farmer, check if we have it locally
          for (final serverFarmer in serverFarmers) {
            try {
              final localFarmer = await _localDataSource.getFarmerByServerId(serverFarmer.id);
              // If we have it locally and it's synced, update it
              if (localFarmer != null && localFarmer.isSynced) {
                localFarmer.name = serverFarmer.name;
                localFarmer.email = serverFarmer.email;
                localFarmer.phone = serverFarmer.phone;
                localFarmer.username = serverFarmer.username;
                localFarmer.imageServerUrl = serverFarmer.image;
                localFarmer.lastSyncedAt = DateTime.now();
                await _localDataSource.updateFarmer(localFarmer);
                print('Updated farmer: ${serverFarmer.name}');
              }
            } catch (e) {
              // Farmer not found locally, create it
              print('Creating new local farmer: ${serverFarmer.name} with syncStatus: 1');
              final now = DateTime.now();
              final localFarmer = FarmerLocalModel(
                id: serverFarmer.id, // Use server ID as local ID
                serverId: serverFarmer.id,
                name: serverFarmer.name,
                email: serverFarmer.email,
                phone: serverFarmer.phone,
                username: serverFarmer.username,
                image: serverFarmer.image, // Set both image fields
                imageServerUrl: serverFarmer.image,
                syncStatus: 1, // Synced
                lastSyncedAt: now,
                createdAt: now,
                updatedAt: now,
              );
              await _localDataSource.updateFarmer(localFarmer);
              print('Saved farmer with syncStatus: ${localFarmer.syncStatus}, isSynced: ${localFarmer.isSynced}');
            }
          }
          print('Merge complete');
        },
      );
    } catch (e) {
      // Ignore errors during fetch
      print('Error during fetchAndMerge: $e');
    }
  }
}

class SyncResult {
  final bool success;
  final String? serverId;
  final String? error;

  SyncResult({
    required this.success,
    this.serverId,
    this.error,
  });
}

class SyncBatchResult {
  final int total;
  final int synced;
  final int failed;
  final List<String> errors;

  SyncBatchResult({
    required this.total,
    required this.synced,
    required this.failed,
    required this.errors,
  });

  bool get hasErrors => errors.isNotEmpty;
  String get summary => 'Synced: $synced/$total, Failed: $failed';
}
