import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:urbanxplorers/features/auth/presentation/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Solo para la guardia de navegación
import 'package:urbanxplorers/features/auth/presentation/screens/map_screen.dart'; // Importa la pantalla del mapa
import 'package:urbanxplorers/features/auth/presentation/screens/add_spot_screen.dart';
import 'package:urbanxplorers/features/auth/presentation/screens/spot_detail_screen.dart';
import 'package:urbanxplorers/features/auth/domain/entities/spot_entity.dart';
import 'package:urbanxplorers/features/auth/presentation/screens/home_screen.dart';
import 'package:urbanxplorers/features/auth/presentation/screens/edit_spot_screen.dart';
import 'package:urbanxplorers/features/auth/presentation/screens/edit_profile_screen.dart';
final appRouter = GoRouter(
  initialLocation: '/',
  // REDIRECCIÓN INTELIGENTE: Si no hay usuario, manda al login
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final tryingToLogin = state.matchedLocation == '/';
    
    if (user == null && !tryingToLogin) return '/';
    if (user != null && tryingToLogin) return '/home';
    
    return null;
  },
  routes: [
  GoRoute(
      path: '/',
      builder: (context, state) => const LoginScreen(),
    ),
GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(), // <--- ANTES DECÍA MapScreen, AHORA HomeScreen
    ),
  GoRoute(
      path: '/add-spot',
      builder: (context, state) {
        // Extraemos los parámetros de la URL query (ej: /add-spot?lat=19.4&lng=-99.1)
        final lat = double.parse(state.uri.queryParameters['lat']!);
        final lng = double.parse(state.uri.queryParameters['lng']!);
        return AddSpotScreen(lat: lat, lng: lng);
      },
    ),
    GoRoute(
      path: '/spot-detail',
      builder: (context, state) {
        // Recibimos el objeto Spot por el parámetro 'extra'
        final spot = state.extra as SpotEntity;
        return SpotDetailScreen(spot: spot);
      },
    ),
    GoRoute(
      path: '/edit-spot',
      builder: (context, state) {
        final spot = state.extra as SpotEntity;
        return EditSpotScreen(spot: spot);
      },
    ),
    GoRoute(
      path: '/edit-profile',
      builder: (context, state) => const EditProfileScreen(),
    ),
  ],
);