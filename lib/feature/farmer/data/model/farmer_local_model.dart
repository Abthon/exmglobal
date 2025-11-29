import 'package:hive/hive.dart';

part 'farmer_local_model.g.dart';

enum SyncStatus {
  pending,   // Not yet synced to server
  synced,    // Successfully synced
  failed,    // Sync failed
}

@HiveType(typeId: 0)
class FarmerLocalModel extends HiveObject {
  @HiveField(0)
  String id; // Local UUID

  @HiveField(1)
  String? serverId; // Backend ID (null until synced)

  @HiveField(2)
  String name;

  @HiveField(3)
  String email;

  @HiveField(4)
  String phone;

  @HiveField(5)
  String username;

  @HiveField(6)
  String? image; // Local path or server URL

  @HiveField(7)
  String? imageServerUrl; // Server URL after upload

  @HiveField(8)
  int syncStatus; // 0=pending, 1=synced, 2=failed

  @HiveField(9)
  DateTime? lastSyncedAt;

  @HiveField(10)
  DateTime createdAt;

  @HiveField(11)
  DateTime updatedAt;

  @HiveField(12)
  String? syncErrorMessage;

  FarmerLocalModel({
    required this.id,
    this.serverId,
    required this.name,
    required this.email,
    required this.phone,
    required this.username,
    this.image,
    this.imageServerUrl,
    this.syncStatus = 0, // Default to pending
    this.lastSyncedAt,
    required this.createdAt,
    required this.updatedAt,
    this.syncErrorMessage,
  });

  // Helper getters
  SyncStatus get status {
    switch (syncStatus) {
      case 0:
        return SyncStatus.pending;
      case 1:
        return SyncStatus.synced;
      case 2:
        return SyncStatus.failed;
      default:
        return SyncStatus.pending;
    }
  }

  bool get isSynced => syncStatus == 1;
  bool get isPending => syncStatus == 0;
  bool get isFailed => syncStatus == 2;

  // Convert to Map for API request
  Map<String, dynamic> toApiJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'username': username,
      'image': imageServerUrl ?? '', // Use server URL if available
    };
  }

  // Create from server response
  factory FarmerLocalModel.fromServerResponse({
    required String localId,
    required String serverId,
    required Map<String, dynamic> json,
  }) {
    final now = DateTime.now();
    return FarmerLocalModel(
      id: localId,
      serverId: serverId,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      username: json['username'] as String,
      image: json['image'] as String?,
      imageServerUrl: json['image'] as String?,
      syncStatus: 1, // Synced
      lastSyncedAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  // Mark as synced
  void markAsSynced(String serverFarmerId, {String? serverImageUrl}) {
    serverId = serverFarmerId;
    print('markAsSynced called for $name: serverImageUrl=$serverImageUrl, current image=$image');
    if (serverImageUrl != null && serverImageUrl.isNotEmpty) {
      imageServerUrl = serverImageUrl;
      image = serverImageUrl; // Update image field to server URL for display
      print('Updated image field to: $image');
    }
    syncStatus = 1;
    lastSyncedAt = DateTime.now();
    syncErrorMessage = null;
    save(); // Save to Hive
  }

  // Mark as failed
  void markAsFailed(String errorMessage) {
    syncStatus = 2;
    syncErrorMessage = errorMessage;
    save(); // Save to Hive
  }

  // Mark as pending (for retry)
  void markAsPending() {
    syncStatus = 0;
    syncErrorMessage = null;
    save(); // Save to Hive
  }

  // Copy with method
  FarmerLocalModel copyWith({
    String? id,
    String? serverId,
    String? name,
    String? email,
    String? phone,
    String? username,
    String? image,
    String? imageServerUrl,
    int? syncStatus,
    DateTime? lastSyncedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncErrorMessage,
  }) {
    return FarmerLocalModel(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      username: username ?? this.username,
      image: image ?? this.image,
      imageServerUrl: imageServerUrl ?? this.imageServerUrl,
      syncStatus: syncStatus ?? this.syncStatus,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncErrorMessage: syncErrorMessage ?? this.syncErrorMessage,
    );
  }
}
