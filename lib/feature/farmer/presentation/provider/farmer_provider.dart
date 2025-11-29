import 'package:exmglobal/feature/auth/presentation/providers/auth_providers.dart';
import 'package:exmglobal/core/network/dio_provider.dart';
import 'package:exmglobal/feature/farmer/data/datasource/farmer_local_data_source.dart';
import 'package:exmglobal/feature/farmer/data/datasource/farmer_remote_data_source.dart';
import 'package:exmglobal/feature/farmer/data/model/farmer_local_model.dart';
import 'package:exmglobal/feature/farmer/data/repositories/farmer_repository_impl.dart';
import 'package:exmglobal/feature/farmer/data/services/farmer_sync_service.dart';
import 'package:exmglobal/feature/farmer/domain/repositories/farmer_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Search Provider
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() {
    return '';
  }

  void update(String query) {
    state = query;
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(() {
  return SearchQueryNotifier();
});

// Data Sources
final farmerLocalDataSourceProvider = Provider<FarmerLocalDataSource>((ref) {
  return FarmerLocalDataSource();
});

final farmerRemoteDataSourceProvider = Provider<FarmerRemoteDataSource>((ref) {
  return FarmerRemoteDataSource(ref.watch(apiServiceProvider));
});

// Sync Service
final farmerSyncServiceProvider = Provider<FarmerSyncService>((ref) {
  return FarmerSyncService(
    localDataSource: ref.watch(farmerLocalDataSourceProvider),
    remoteDataSource: ref.watch(farmerRemoteDataSourceProvider),
  );
});

// Repository
final farmerRepositoryProvider = Provider<FarmerRepository>((ref) {
  return FarmerRepositoryImpl(
    localDataSource: ref.watch(farmerLocalDataSourceProvider),
    remoteDataSource: ref.watch(farmerRemoteDataSourceProvider),
    syncService: ref.watch(farmerSyncServiceProvider),
  );
});

// List Provider (Offline-first: reads from local Hive)
final farmerListProvider = FutureProvider<List<FarmerLocalModel>>((ref) async {
  final repository = ref.watch(farmerRepositoryProvider);
  final search = ref.watch(searchQueryProvider);
  
  // Convert empty string to null for search
  final searchQuery = search.trim().isEmpty ? null : search.trim();
  
  // Get farmers from local database (works offline)
  return await repository.getLocalFarmers(search: searchQuery);
});

// Sync Stats Provider
final syncStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final repository = ref.watch(farmerRepositoryProvider);
  return await repository.getSyncStats();
});

// Controller for actions (Add Farmer)
class FarmerController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  // Add farmer locally (works offline)
  Future<bool> addFarmer(Map<String, dynamic> data) async {
    state = const AsyncValue.loading();
    final repository = ref.read(farmerRepositoryProvider);

    try {
      // Add to local database immediately (offline-first)
      await repository.addFarmerLocally(data);
      
      state = const AsyncValue.data(null);
      // Refresh the list after successful addition
      ref.invalidate(farmerListProvider);
      ref.invalidate(syncStatsProvider);
      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  // Sync pending farmers to server
  Future<SyncBatchResult> syncPending() async {
    final repository = ref.read(farmerRepositoryProvider);
    final currentUserState = ref.read(currentUserProvider);
    final userId = currentUserState.value?.id ?? 'unknown';
    
    final result = await repository.syncPendingFarmers(userId);
    
    // Refresh lists after sync
    ref.invalidate(farmerListProvider);
    ref.invalidate(syncStatsProvider);
    
    return result;
  }

  // Retry failed farmers
  Future<SyncBatchResult> retryFailed() async {
    final repository = ref.read(farmerRepositoryProvider);
    final currentUserState = ref.read(currentUserProvider);
    final userId = currentUserState.value?.id ?? 'unknown';
    
    final result = await repository.retryFailedFarmers(userId);
    
    // Refresh lists after retry
    ref.invalidate(farmerListProvider);
    ref.invalidate(syncStatsProvider);
    
    return result;
  }

  // Delete farmer locally
  Future<bool> deleteFarmer(String id) async {
    try {
      final repository = ref.read(farmerRepositoryProvider);
      await repository.deleteFarmerLocally(id);
      
      // Refresh the list
      ref.invalidate(farmerListProvider);
      ref.invalidate(syncStatsProvider);
      return true;
    } catch (e) {
      return false;
    }
  }
}

final farmerControllerProvider = NotifierProvider<FarmerController, AsyncValue<void>>(() {
  return FarmerController();
});
