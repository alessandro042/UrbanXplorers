import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

// ESTA LÍNEA ES LA CLAVE: Conecta la Interfaz (Domain) con esta Implementación (Data)
@LazySingleton(as: IAuthRepository)
class AuthRepositoryImpl implements IAuthRepository {
  final FirebaseAuth _firebaseAuth;

  // El sistema inyectará FirebaseAuth automáticamente
  AuthRepositoryImpl(this._firebaseAuth);

  // Mapeador auxiliar: De FirebaseUser -> UserEntity
  UserEntity? _mapFirebaseUser(User? user) {
    if (user == null) return null;
    return UserEntity(
      id: user.uid,
      email: user.email ?? '',
      name: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  @override
  Stream<UserEntity?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(_mapFirebaseUser);

  @override
  UserEntity? get currentUser => _mapFirebaseUser(_firebaseAuth.currentUser);

@override
  Future<void> updateProfile({required String name, File? photoFile}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return;

    // 1. Actualizar Nombre
    await user.updateDisplayName(name);

    // 2. Si hay foto, subirla y actualizar URL
    if (photoFile != null) {
      // Guardamos en: users_photos/{uid}.jpg
      // Al usar el mismo nombre, sobrescribimos la anterior (ahorra espacio)
      final ref = FirebaseStorage.instance.ref().child('users_photos/${user.uid}.jpg');
      await ref.putFile(photoFile);
      final url = await ref.getDownloadURL();
      
      await user.updatePhotoURL(url);
    }

    // 3. Recargar usuario para que la App vea los cambios al instante
    await user.reload();
  }

  @override
  Future<void> registerWithEmail({required String email, required String password}) async {
    try {
      await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e);
    }
  }

  @override
  Future<void> signInWithEmail({required String email, required String password}) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e);
    }
  }

  @override
  Future<void> signOut() => _firebaseAuth.signOut();

  String _handleFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No existe usuario con ese correo.';
      case 'wrong-password':
        return 'La contraseña es incorrecta.';
      case 'email-already-in-use':
        return 'Este correo ya está registrado.';
      case 'weak-password':
        return 'La contraseña es muy débil.';
      default:
        return 'Error: ${e.message}';
    }
  }
}