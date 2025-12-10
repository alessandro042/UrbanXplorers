class UserEntity {
  final String id;
  final String email;
  final String? photoUrl;
  final String? name;

  UserEntity({
    required this.id,
    required this.email,
    this.photoUrl,
    this.name,
  });
}