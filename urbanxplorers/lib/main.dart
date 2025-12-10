import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:urbanxplorers/core/router/app_router.dart';
import 'package:urbanxplorers/injection.dart';
import 'package:urbanxplorers/core/services/push_notification_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Inicializar Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2. Inicializar Notificaciones
  await PushNotificationService.initialize();

  // 3. Inyectar dependencias
  configureDependencies();

  runApp(const UrbanXplorersApp());
}

class UrbanXplorersApp extends StatelessWidget {
  const UrbanXplorersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'UrbanXplorers',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter, // Usa GoRouter
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0066FF),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Color(0xFF0066FF),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
    );
  }
}