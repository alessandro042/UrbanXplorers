import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Necesario para sacar datos del usuario actual
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/spot_entity.dart';
import '../../domain/repositories/spot_repository.dart';

@LazySingleton(as: ISpotRepository)
class SpotRepositoryImpl implements ISpotRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  SpotRepositoryImpl(this._firestore, this._storage);

  @override
  Stream<List<SpotEntity>> getSpots() {
    return _firestore.collection('spots')
      .orderBy('createdAt', descending: true)
      .snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return SpotEntity(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          category: data['category'] ?? 'other',
          imageUrl: data['imageUrl'] ?? '',
          latitude: (data['location'] as GeoPoint).latitude,
          longitude: (data['location'] as GeoPoint).longitude,
          userId: data['userId'] ?? '',
          likedBy: List<String>.from(data['likedBy'] ?? []),
          // LEER DATOS DEL AUTOR
          userName: data['userName'], 
          userPhotoUrl: data['userPhotoUrl'],
        );
      }).toList();
    });
  }

  @override
  Future<void> createSpot({
    required String title,
    required String description,
    required String category,
    required double lat,
    required double lng,
    required File imageFile,
    required String userId,
  }) async {
    try {
      // 1. Subir imagen del lugar
      final String imageId = const Uuid().v4();
      final ref = _storage.ref().child('spots_images/$userId/$imageId.jpg');
      await ref.putFile(imageFile);
      final String downloadUrl = await ref.getDownloadURL();

      // 2. Obtener datos del autor actual para guardarlos en el post
      final currentUser = FirebaseAuth.instance.currentUser;

      // 3. Guardar todo en Firestore
      await _firestore.collection('spots').add({
        'title': title,
        'description': description,
        'category': category,
        'imageUrl': downloadUrl,
        'location': GeoPoint(lat, lng),
        'userId': userId,
        'likedBy': [],
        'createdAt': FieldValue.serverTimestamp(),
        // GUARDAR FIRMA DEL AUTOR
        'userName': currentUser?.displayName ?? 'Explorador',
        'userPhotoUrl': currentUser?.photoURL,
      });
    } catch (e) {
      throw Exception('Error al crear spot: $e');
    }
  }

  @override
  Future<void> updateSpot({
    required String spotId,
    required String title,
    required String description,
    required String category,
    File? newImageFile,
  }) async {
    final Map<String, dynamic> data = {
      'title': title,
      'description': description,
      'category': category,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (newImageFile != null) {
      final String imageId = const Uuid().v4();
      final ref = _storage.ref().child('spots_updates/$imageId.jpg');
      await ref.putFile(newImageFile);
      final String downloadUrl = await ref.getDownloadURL();
      data['imageUrl'] = downloadUrl;
    }

    await _firestore.collection('spots').doc(spotId).update(data);
  }

  @override
  Future<void> deleteSpot(String spotId) async {
    await _firestore.collection('spots').doc(spotId).delete();
  }

  @override
  Future<void> toggleLike({required String spotId, required String userId}) async {
    final docRef = _firestore.collection('spots').doc(spotId);
    final doc = await docRef.get();
    final List<dynamic> likes = doc.data()?['likedBy'] ?? [];

    if (likes.contains(userId)) {
      await docRef.update({'likedBy': FieldValue.arrayRemove([userId])});
    } else {
      await docRef.update({'likedBy': FieldValue.arrayUnion([userId])});
    }
  }
}