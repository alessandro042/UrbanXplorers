import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';
import 'dart:io';
// --- EVENTOS (Lo que la UI le pide al Bloc) ---
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class CheckAuthStatus extends AuthEvent {} // Verificar si ya está logueado al iniciar

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  LoginRequested(this.email, this.password);
}


class UpdateProfileEvent extends AuthEvent {
  final String name;
  final File? photo;
  UpdateProfileEvent({required this.name, this.photo});
}

class RegisterRequested extends AuthEvent {
  final String email;
  final String password;
  RegisterRequested(this.email, this.password);
}

class LogoutRequested extends AuthEvent {}

// --- ESTADOS (Lo que el Bloc le responde a la UI) ---
abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class Authenticated extends AuthState {
  final UserEntity user;
  Authenticated(this.user);
}
class Unauthenticated extends AuthState {}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

// --- BLOC (La lógica maestra) ---
@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final IAuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    
    // 1. Verificar sesión al inicio
    on<CheckAuthStatus>((event, emit) async {
      final user = _authRepository.currentUser;
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    });

    // 2. Manejar Login
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        await _authRepository.signInWithEmail(
          email: event.email, 
          password: event.password
        );
        final user = _authRepository.currentUser;
        emit(Authenticated(user!)); // ¡Éxito!
      } catch (e) {
        emit(AuthError(e.toString())); // Error
        emit(Unauthenticated()); // Regresamos al estado base
      }
    });

    // 3. Manejar Registro
    on<RegisterRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        await _authRepository.registerWithEmail(
          email: event.email, 
          password: event.password
        );
        final user = _authRepository.currentUser;
        emit(Authenticated(user!));
      } catch (e) {
        emit(AuthError(e.toString()));
        emit(Unauthenticated());
      }
    });

    // 4. Logout
    on<LogoutRequested>((event, emit) async {
      await _authRepository.signOut();
      emit(Unauthenticated());
    });


    on<UpdateProfileEvent>((event, emit) async {
      emit(AuthLoading());
      try {
        await _authRepository.updateProfile(
          name: event.name,
          photoFile: event.photo,
        );
        // Volvemos a emitir Authenticated para refrescar la UI con los datos nuevos
        emit(Authenticated(_authRepository.currentUser!));
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });
  }
}