class FarmerEntity {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String username;
  final String? image;
  final bool emailVerified;
  final String memberRole;
  final String createdAt;

  const FarmerEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.username,
    required this.emailVerified,
    required this.memberRole,
    required this.createdAt,
    this.image, // Make optional since it's nullable
  });
}
