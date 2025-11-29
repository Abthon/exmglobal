import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:exmglobal/core/error/failures.dart';
import 'package:exmglobal/feature/farmer/data/datasource/farmer_local_data_source.dart';
import 'package:exmglobal/feature/farmer/data/datasource/farmer_remote_data_source.dart';
import 'package:exmglobal/feature/farmer/data/model/farmer_local_model.dart';
import 'package:exmglobal/feature/farmer/data/services/farmer_sync_service.dart';
import 'package:exmglobal/feature/farmer/domain/entities/farmer_entity.dart';
import 'package:exmglobal/feature/farmer/domain/repositories/farmer_repository.dart';

class FarmerRepositoryImpl implements FarmerRepository {
  final FarmerLocalDataSource _localDataSource;
  final FarmerRemoteDataSource _remoteDataSource;
  final FarmerSyncService _syncService;

  FarmerRepositoryImpl({
    required FarmerLocalDataSource localDataSource,
    required FarmerRemoteDataSource remoteDataSource,
    required FarmerSyncService syncService,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _syncService = syncService;

  // Local operations (offline-first)
  @override
  Future<List<FarmerLocalModel>> getLocalFarmers({String? search}) async {
    if (search != null && search.trim().isNotEmpty) {
      return await _localDataSource.searchFarmers(search);
    }
    return await _localDataSource.getAllFarmers();
  }

  @override
  Future<FarmerLocalModel> addFarmerLocally(Map<String, dynamic> data) async {
    return await _localDataSource.createFarmer(
      name: data['name'] as String,
      email: data['email'] as String,
      phone: data['phone'] as String,
      username: data['username'] as String,
      imagePath: data['image'] as String?,
    );
  }

  @override
  Future<void> deleteFarmerLocally(String id) async {
    await _localDataSource.deleteFarmer(id);
  }

  // Remote operations (when online)
  @override
  Future<Either<Failure, List<FarmerEntity>>> getFarmersFromServer({String? search}) async {
    return await _remoteDataSource.getFarmers(search: search);
  }

  @override
  Future<Either<Failure, FarmerEntity>> addFarmerToServer(Map<String, dynamic> data) async {
    return await _remoteDataSource.addFarmer(data);
  }

  @override
  Future<Either<Failure, String>> uploadImage(File file, {required String refId}) async {
    return await _remoteDataSource.uploadImage(file, refId: refId);
  }

  // Sync operations
  @override
  Future<SyncBatchResult> syncPendingFarmers(String userId) async {
    return await _syncService.syncAllPending(userId);
  }

  @override
  Future<SyncBatchResult> retryFailedFarmers(String userId) async {
    return await _syncService.retryFailed(userId);
  }

  @override
  Future<void> fetchAndMergeFromServer() async {
    await _syncService.fetchAndMerge();
  }

  @override
  Future<Map<String, int>> getSyncStats() async {
    return await _localDataSource.getSyncStats();
  }

  @override
  Future<void> clearLocalFarmers() async {
    await _localDataSource.clearAll();
  }
}
