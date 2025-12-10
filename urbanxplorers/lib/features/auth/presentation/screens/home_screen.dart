import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:urbanxplorers/features/auth/presentation/screens/feed_screen.dart';
import 'package:urbanxplorers/features/auth/presentation/screens/map_screen.dart';
// IMPORTANTE: Importar la nueva pantalla de perfil
import 'package:urbanxplorers/features/auth/presentation/screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Lista de pantallas del menú inferior
  final List<Widget> _screens = [
    const MapScreen(),      // Tab 0: Mapa
    const FeedScreen(),     // Tab 1: Feed
    const ProfileScreen(),  // Tab 2: <--- AQUÍ ESTABA EL ERROR (Antes llamaba a _ProfilePlaceholder)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}