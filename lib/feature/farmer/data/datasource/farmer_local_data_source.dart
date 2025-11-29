import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../model/farmer_local_model.dart';

class FarmerLocalDataSource {
  static const String _boxName = 'farmers';
  final Uuid _uuid = const Uuid();

  Future<Box<FarmerLocalModel>> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox<FarmerLocalModel>(_boxName);
    }
    return Hive.box<FarmerLocalModel>(_boxName);
  }

  // Create a new farmer locally
  Future<FarmerLocalModel> createFarmer({
    required String name,
    required String email,
    required String phone,
    required String username,
    String? imagePath,
  }) async {
    final box = await _getBox();
    final now = DateTime.now();
    
    final farmer = FarmerLocalModel(
      id: _uuid.v4(),
      name: name,
      email: email,
      phone: phone,
      username: username,
      image: imagePath,
      syncStatus: 0, // Pending
      createdAt: now,
      updatedAt: now,
    );

    await box.put(farmer.id, farmer);
    return farmer;
  }

  // Get all farmers
  Future<List<FarmerLocalModel>> getAllFarmers() async {
    final box = await _getBox();
    final farmers = box.values.toList();
    print('getAllFarmers: Retrieved ${farmers.length} farmers from Hive');
    for (final farmer in farmers) {
      print('  - ${farmer.name}: syncStatus=${farmer.syncStatus}');
    }
    return farmers;
  }

  // Get farmers by sync status
  Future<List<FarmerLocalModel>> getFarmersByStatus(SyncStatus status) async {
    final box = await _getBox();
    final statusInt = status == SyncStatus.pending ? 0 : status == SyncStatus.synced ? 1 : 2;
    return box.values.where((f) => f.syncStatus == statusInt).toList();
  }

  // Get pending farmers (not synced)
  Future<List<FarmerLocalModel>> getPendingFarmers() async {
    return getFarmersByStatus(SyncStatus.pending);
  }

  // Get synced farmers
  Future<List<FarmerLocalModel>> getSyncedFarmers() async {
    return getFarmersByStatus(SyncStatus.synced);
  }

  // Get failed farmers
  Future<List<FarmerLocalModel>> getFailedFarmers() async {
    return getFarmersByStatus(SyncStatus.failed);
  }

  // Get farmer by ID
  Future<FarmerLocalModel?> getFarmerById(String id) async {
    final box = await _getBox();
    return box.get(id);
  }

  // Get farmer by server ID
  Future<FarmerLocalModel?> getFarmerByServerId(String serverId) async {
    final box = await _getBox();
    return box.values.firstWhere(
      (f) => f.serverId == serverId,
      orElse: () => throw Exception('Farmer not found'),
    );
  }

  // Update farmer
  Future<void> updateFarmer(FarmerLocalModel farmer) async {
    final box = await _getBox();
    farmer.updatedAt = DateTime.now();
    print('Saving farmer ${farmer.name} to Hive with syncStatus: ${farmer.syncStatus}');
    await box.put(farmer.id, farmer);
    
    // Verify it was saved correctly
    final saved = box.get(farmer.id);
    if (saved != null) {
      print('Verified saved farmer ${saved.name}: syncStatus=${saved.syncStatus}');
    }
  }

  // Delete farmer
  Future<void> deleteFarmer(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }

  // Mark farmer as synced
  Future<void> markAsSynced(String localId, String serverId, {String? serverImageUrl}) async {
    final box = await _getBox();
    final farmer = box.get(localId);
    if (farmer != null) {
      farmer.markAsSynced(serverId, serverImageUrl: serverImageUrl);
    }
  }

  // Mark farmer as failed
  Future<void> markAsFailed(String localId, String errorMessage) async {
    final box = await _getBox();
    final farmer = box.get(localId);
    if (farmer != null) {
      farmer.markAsFailed(errorMessage);
    }
  }

  // Mark farmer as pending (for retry)
  Future<void> markAsPending(String localId) async {
    final box = await _getBox();
    final farmer = box.get(localId);
    if (farmer != null) {
      farmer.markAsPending();
    }
  }

  // Search farmers locally
  Future<List<FarmerLocalModel>> searchFarmers(String query) async {
    final box = await _getBox();
    final lowerQuery = query.toLowerCase();
    
    return box.values.where((farmer) {
      return farmer.name.toLowerCase().contains(lowerQuery) ||
             farmer.email.toLowerCase().contains(lowerQuery) ||
             farmer.phone.contains(lowerQuery) ||
             farmer.username.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Get sync statistics
  Future<Map<String, int>> getSyncStats() async {
    final box = await _getBox();
    final farmers = box.values.toList();
    
    return {
      'total': farmers.length,
      'pending': farmers.where((f) => f.isPending).length,
      'synced': farmers.where((f) => f.isSynced).length,
      'failed': farmers.where((f) => f.isFailed).length,
    };
  }

  // Clear all farmers (use with caution)
  Future<void> clearAll() async {
    final box = await _getBox();
    await box.clear();
  }

  // Close box
  Future<void> close() async {
    final box = await _getBox();
    await box.close();
  }
}
