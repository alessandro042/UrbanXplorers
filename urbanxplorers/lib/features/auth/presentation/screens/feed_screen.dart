import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:urbanxplorers/features/auth/domain/entities/spot_entity.dart';
import 'package:urbanxplorers/features/auth/presentation/bloc/spots_bloc.dart';
import 'package:urbanxplorers/injection.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<SpotsBloc>()..add(LoadSpots()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Descubrimientos"),
          elevation: 0,
        ),
        body: BlocBuilder<SpotsBloc, SpotsState>(
          builder: (context, state) {
            if (state is SpotsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is SpotsLoaded) {
              if (state.spots.isEmpty) {
                return const Center(child: Text("No hay lugares aún. ¡Sé el primero!"));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.spots.length,
                itemBuilder: (context, index) {
                  final spot = state.spots[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/spot-detail', extra: spot),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // --- HEADER DEL AUTOR (NUEVO) ---
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundImage: spot.userPhotoUrl != null 
                                      ? NetworkImage(spot.userPhotoUrl!) 
                                      : null,
                                  child: spot.userPhotoUrl == null 
                                      ? const Icon(Icons.person, size: 16) 
                                      : null,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  spot.userName ?? "Usuario",
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const Spacer(),
                                // Badge de Categoría
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    spot.category.toUpperCase(),
                                    style: const TextStyle(fontSize: 10, color: Colors.blue, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // --- IMAGEN ---
                          SizedBox(
                            height: 250, // Un poco más alto para lucir la foto
                            width: double.infinity,
                            child: CachedNetworkImage(
                              imageUrl: spot.imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(color: Colors.grey[300]),
                              errorWidget: (_, __, ___) => const Icon(Icons.error),
                            ),
                          ),
                          
                          // --- CONTENIDO ---
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ACCIONES (SOLO LIKES, SIN COMENTARIOS)
                                Row(
                                  children: [
                                    _LikeButton(spot: spot),
                                    const Spacer(),
                                    const Icon(Icons.share, color: Colors.grey), // Botón decorativo
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Título y Descripción
                                Text(
                                  spot.title,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  spot.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
            return const Center(child: Text("Error cargando lugares"));
          },
        ),
      ),
    );
  }
}

class _LikeButton extends StatelessWidget {
  final SpotEntity spot;
  const _LikeButton({required this.spot});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final isLiked = userId != null && spot.likedBy.contains(userId);

    return InkWell(
      onTap: () {
        if (userId == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Inicia sesión para dar like")));
          return;
        }
        context.read<SpotsBloc>().add(ToggleLikeEvent(spot.id, userId));
      },
      child: Row(
        children: [
          Icon(
            isLiked ? Icons.favorite : Icons.favorite_border,
            color: isLiked ? Colors.red : Colors.black87, // Cambio estético a negro/rojo
            size: 28,
          ),
          const SizedBox(width: 6),
          Text(
            "${spot.likedBy.length} likes",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}