class UserEntity {
  final String id;
  final String email;
  final String name;
  final String? role;
  final String? image;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.role,
    this.image,
  });
}