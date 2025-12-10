import '../entities/user_entity.dart';
import 'dart:io';

abstract class IAuthRepository {
  // Stream para saber si el usuario está logueado en tiempo real
  Stream<UserEntity?> get authStateChanges;
  
  UserEntity? get currentUser;

  Future<void> signInWithEmail({required String email, required String password});
  
  Future<void> registerWithEmail({required String email, required String password});
  
  Future<void> updateProfile({required String name, File? photoFile});

  Future<void> signOut();
}