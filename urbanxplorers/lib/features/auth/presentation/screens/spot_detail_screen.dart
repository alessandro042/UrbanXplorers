import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:urbanxplorers/features/auth/domain/entities/spot_entity.dart';
import 'package:urbanxplorers/features/auth/presentation/bloc/spots_bloc.dart';
import 'package:urbanxplorers/injection.dart';

class SpotDetailScreen extends StatelessWidget {
  final SpotEntity spot;

  const SpotDetailScreen({super.key, required this.spot});

  Future<void> _launchMaps() async {
    try {
      final url = Uri.parse("google.navigation:q=${spot.latitude},${spot.longitude}&mode=d");
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        final webUrl = Uri.parse("https://www.google.com/maps/search/?api=1&query=${spot.latitude},${spot.longitude}");
        await launchUrl(webUrl);
      }
    } catch (e) {
      debugPrint("Error lanzando mapa: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final currentUserId = currentUser?.uid;
    final isOwner = (currentUserId != null && currentUserId == spot.userId);
    final isLiked = spot.likedBy.contains(currentUserId);

    return BlocProvider.value(
      value: getIt<SpotsBloc>(),
      child: BlocListener<SpotsBloc, SpotsState>(
        listener: (context, state) {
          if (state is SpotDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lugar eliminado")));
            context.pop();
          }
        },
        child: Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300.0,
                pinned: true,
                actions: [
                  Container(
                    margin: const EdgeInsets.only(right: 16),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black26),
                    child: IconButton(
                      icon: Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isLiked ? Colors.red : Colors.white,
                      ),
                      onPressed: () {
                        if (currentUserId != null) {
                          context.read<SpotsBloc>().add(ToggleLikeEvent(spot.id, currentUserId));
                        }
                      },
                    ),
                  )
                ],
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    spot.title,
                    style: const TextStyle(
                      color: Colors.white,
                      shadows: [Shadow(color: Colors.black, blurRadius: 10)]
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: spot.id,
                        child: CachedNetworkImage(
                          imageUrl: spot.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(color: Colors.grey[300]),
                          errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
                        ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black54, Colors.transparent],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // INFO DEL AUTOR (NUEVO)
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundImage: spot.userPhotoUrl != null 
                                ? NetworkImage(spot.userPhotoUrl!) 
                                : null,
                            child: spot.userPhotoUrl == null 
                                ? const Icon(Icons.person) 
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                spot.userName ?? "Explorador",
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Text(
                                spot.category.toUpperCase(),
                                style: const TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      const Text("Descripción", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(spot.description, style: const TextStyle(fontSize: 16, height: 1.5)),
                      
                      const SizedBox(height: 32),
                      
                      // BOTONES DE ACCIÓN
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _launchMaps,
                              icon: const Icon(Icons.directions),
                              label: const Text("Cómo llegar"),
                              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                            ),
                          ),
                          if (isOwner) ...[
                            const SizedBox(width: 12),
                            IconButton.filledTonal(
                              onPressed: () => context.push('/edit-spot', extra: spot),
                              icon: const Icon(Icons.edit, color: Colors.orange),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text("¿Eliminar?"),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          context.read<SpotsBloc>().add(DeleteSpotEvent(spot.id));
                                        },
                                        child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(Icons.delete, color: Colors.red),
                            ),
                          ]
                        ],
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}