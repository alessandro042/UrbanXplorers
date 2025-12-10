import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:urbanxplorers/features/auth/domain/entities/spot_entity.dart';
import 'package:urbanxplorers/features/auth/presentation/bloc/spots_bloc.dart';
import 'package:urbanxplorers/injection.dart';

// --- MODELO DE BADGE (Lógica de Gamificación) ---
class Badge {
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final bool Function(List<SpotEntity> mySpots, int totalLikes) condition;

  Badge({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.condition,
  });
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtenemos el usuario actual de Firebase (se actualiza al editar perfil)
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid;

    return BlocProvider.value(
      // Cargamos los spots al entrar para calcular las medallas en tiempo real
      value: getIt<SpotsBloc>()..add(LoadSpots()), 
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Mi Perfil"),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              onPressed: () {
                FirebaseAuth.instance.signOut();
                context.go('/'); // Volver al Login
              },
            )
          ],
        ),
        body: BlocBuilder<SpotsBloc, SpotsState>(
          builder: (context, state) {
            if (state is SpotsLoading) return const Center(child: CircularProgressIndicator());
            
            if (state is SpotsLoaded) {
              // --- MOTOR DE GAMIFICACIÓN ---
              
              // 1. Filtramos MIS lugares
              final mySpots = state.spots.where((s) => s.userId == userId).toList();
              
              // 2. Calculamos MIS likes totales recibidos
              final totalLikesRecibidos = mySpots.fold(0, (sum, spot) => sum + spot.likedBy.length);

              // 3. Definimos las medallas y verificamos si se cumplen las condiciones
              final List<Badge> allBadges = [
                Badge(
                  name: "Primeros Pasos",
                  description: "Sube tu primer lugar.",
                  icon: Icons.directions_walk,
                  color: Colors.green,
                  condition: (spots, likes) => spots.isNotEmpty,
                ),
                Badge(
                  name: "Guía Local",
                  description: "Sube 5 lugares.",
                  icon: Icons.map,
                  color: Colors.blue,
                  condition: (spots, likes) => spots.length >= 5,
                ),
                Badge(
                  name: "Amado",
                  description: "Recibe tu primer like.",
                  icon: Icons.favorite,
                  color: Colors.pink,
                  condition: (spots, likes) => likes >= 1,
                ),
                Badge(
                  name: "Influencer",
                  description: "Recibe 10 likes en total.",
                  icon: Icons.star,
                  color: Colors.amber,
                  condition: (spots, likes) => likes >= 10,
                ),
                Badge(
                  name: "Cultural",
                  description: "Sube un Museo.",
                  icon: Icons.museum,
                  color: Colors.purple,
                  condition: (spots, likes) => spots.any((s) => s.category == 'museum'),
                ),
              ];

              // Determinamos qué nombre mostrar (Nombre Real > Email > "Explorador")
              final displayName = (user?.displayName != null && user!.displayName!.isNotEmpty) 
                  ? user.displayName 
                  : (user?.email ?? 'Explorador');

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // --- CABECERA DE USUARIO ---
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.blue.shade100,
                      backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                      // Si no tiene foto, mostramos la inicial de su nombre
                      child: user?.photoURL == null 
                          ? Text(displayName?.substring(0, 1).toUpperCase() ?? "U", style: const TextStyle(fontSize: 40)) 
                          : null,
                    ),
                    const SizedBox(height: 16),
                    
                    Text(
                      displayName ?? 'Usuario',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    
                    // BOTÓN EDITAR PERFIL
                    TextButton.icon(
                      onPressed: () {
                        context.push('/edit-profile');
                      },
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text("Editar Perfil"),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey[700],
                        visualDensity: VisualDensity.compact,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // --- TARJETAS DE ESTADÍSTICAS ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatCard("Spots", "${mySpots.length}"),
                        _StatCard("Likes", "$totalLikesRecibidos"),
                        _StatCard("Nivel", _calculateLevel(mySpots.length)),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // --- VITRINA DE TROFEOS (BADGES) ---
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Mis Insignias", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 16),
                    
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(), // Para que no haga scroll doble
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 0.8,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: allBadges.length,
                      itemBuilder: (context, index) {
                        final badge = allBadges[index];
                        final isUnlocked = badge.condition(mySpots, totalLikesRecibidos);
                        
                        return Tooltip(
                          message: "${badge.name}\n${badge.description}",
                          triggerMode: TooltipTriggerMode.tap,
                          child: Container(
                            decoration: BoxDecoration(
                              color: isUnlocked ? badge.color.withOpacity(0.1) : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: isUnlocked ? Border.all(color: badge.color, width: 2) : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  badge.icon, 
                                  size: 40, 
                                  color: isUnlocked ? badge.color : Colors.grey.shade400
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  badge.name,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12, 
                                    fontWeight: FontWeight.bold,
                                    color: isUnlocked ? Colors.black87 : Colors.grey
                                  ),
                                ),
                                if (!isUnlocked)
                                  const Icon(Icons.lock, size: 12, color: Colors.grey)
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            }
            return const Center(child: Text("Error cargando perfil"));
          },
        ),
      ),
    );
  }

  // Lógica simple para calcular nivel textual
  String _calculateLevel(int spotsCount) {
    if (spotsCount >= 10) return "Experto";
    if (spotsCount >= 5) return "Avanzado";
    if (spotsCount >= 1) return "Explorador";
    return "Turista";
  }
}

// Widget auxiliar para las tarjetas de números
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}