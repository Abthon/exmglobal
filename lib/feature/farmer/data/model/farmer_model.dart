import 'package:exmglobal/feature/farmer/domain/entities/farmer_entity.dart';

class FarmerModel extends FarmerEntity {
  const FarmerModel({
    required super.id,
    required super.name,
    required super.email,
    required super.phone,
    required super.username,
    required super.image,
    required super.emailVerified,
    required super.memberRole,
    required super.createdAt,
  });

  factory FarmerModel.fromJson(Map<String, dynamic> json) {
    return FarmerModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      username: json['username'] as String,
      image: json['image'] as String? ?? '', // Handle null images
      emailVerified: json['emailVerified'] as bool? ?? false, // Handle null
      memberRole: json['memberRole'] as String? ?? 'member', // Handle null
      createdAt: json['createdAt'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'username': username,
      'image': image,
      'emailVerified': emailVerified,
      'memberRole': memberRole,
      'createdAt': createdAt,
    };
  }
}

class FarmerListResponse {
  final List<FarmerModel> farmers;
  final String? organizationId;
  final int total;

  FarmerListResponse({
    required this.farmers,
    this.organizationId,
    required this.total,
  });

  factory FarmerListResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    if (data == null) return FarmerListResponse(farmers: [], total: 0);

    final list = (data['farmers'] as List?)
            ?.map((e) => FarmerModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return FarmerListResponse(
      farmers: list,
      organizationId: data['organizationId'] as String?,
      total: data['total'] as int? ?? 0,
    );
  }
}

class FarmerResponse {
  final FarmerModel farmer;
  final String message;

  FarmerResponse({required this.farmer, required this.message});

  factory FarmerResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return FarmerResponse(
      farmer: FarmerModel.fromJson(data['farmer'] as Map<String, dynamic>),
      message: data['message'] as String? ?? '',
    );
  }
}
