import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:exmglobal/core/error/failures.dart';
import 'package:exmglobal/feature/farmer/domain/entities/farmer_entity.dart';
import '../../data/model/farmer_local_model.dart';
import '../../data/services/farmer_sync_service.dart';

abstract class FarmerRepository {
  // Local operations (offline-first)
  Future<List<FarmerLocalModel>> getLocalFarmers({String? search});
  Future<FarmerLocalModel> addFarmerLocally(Map<String, dynamic> data);
  Future<void> deleteFarmerLocally(String id);
  
  // Remote operations (when online)
  Future<Either<Failure, List<FarmerEntity>>> getFarmersFromServer({String? search});
  Future<Either<Failure, FarmerEntity>> addFarmerToServer(Map<String, dynamic> data);
  Future<Either<Failure, String>> uploadImage(File file, {required String refId});
  
  // Sync operations
  Future<SyncBatchResult> syncPendingFarmers(String userId);
  Future<SyncBatchResult> retryFailedFarmers(String userId);
  Future<void> fetchAndMergeFromServer();
  Future<Map<String, int>> getSyncStats();
  Future<void> clearLocalFarmers();
}
