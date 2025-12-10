import '../entities/spot_entity.dart';
import 'dart:io'; // Para cuando subamos fotos

abstract class ISpotRepository {
  // Obtener todos los spots en tiempo real
  Stream<List<SpotEntity>> getSpots();

  // Crear un nuevo spot (con foto)
  Future<void> createSpot({
    required String title,
    required String description,
    required String category,
    required double lat,
    required double lng,
    required File imageFile, // La foto es obligatoria
    required String userId,
  });

  Future<void> updateSpot({
    required String spotId,
    required String title,
    required String description,
    required String category,
    File? newImageFile, // Opcional: Si es null, no cambiamos la foto
  });
  
  // Borrar un spot (solo si eres el dueño)
  Future<void> deleteSpot(String spotId);

  Future<void> toggleLike({required String spotId, required String userId});
}