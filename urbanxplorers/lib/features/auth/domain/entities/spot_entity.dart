class SpotEntity {
  final String id;
  final String title;
  final String description;
  final String category;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final String userId;
  final List<String> likedBy; 
  final String? userName;
  final String? userPhotoUrl;

  SpotEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.userId,
    this.likedBy = const [],
    this.userName,     // Puede ser null si el spot es viejo
    this.userPhotoUrl, // Puede ser null
  });
}