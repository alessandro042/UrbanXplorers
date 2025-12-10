import 'dart:async';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/spot_entity.dart';
import '../../domain/repositories/spot_repository.dart';

// --- EVENTOS ---
abstract class SpotsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadSpots extends SpotsEvent {}

class UpdateSpotsList extends SpotsEvent {
  final List<SpotEntity> spots;
  UpdateSpotsList(this.spots);
}

class CreateSpotEvent extends SpotsEvent {
  final String title;
  final String description;
  final String category;
  final double lat;
  final double lng;
  final File image;
  final String userId;

  CreateSpotEvent({
    required this.title,
    required this.description,
    required this.category,
    required this.lat,
    required this.lng,
    required this.image,
    required this.userId,
  });
}

class ToggleLikeEvent extends SpotsEvent {
  final String spotId;
  final String userId;
  ToggleLikeEvent(this.spotId, this.userId);
}

// NUEVO: Evento para borrar
class DeleteSpotEvent extends SpotsEvent {
  final String spotId;
  DeleteSpotEvent(this.spotId);
}

class UpdateSpotEvent extends SpotsEvent {
  final String spotId;
  final String title;
  final String description;
  final String category;
  final File? newImage;

  UpdateSpotEvent({
    required this.spotId,
    required this.title,
    required this.description,
    required this.category,
    this.newImage,
  });
}

// --- ESTADOS ---
abstract class SpotsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SpotUpdated extends SpotsState {} // Para cerrar la pantalla y avisar

class SpotsInitial extends SpotsState {}
class SpotsLoading extends SpotsState {}
class SpotsLoaded extends SpotsState {
  final List<SpotEntity> spots;
  SpotsLoaded(this.spots);
  
  @override
  List<Object?> get props => [spots];
}
class SpotOperationSuccess extends SpotsState {}
class SpotDeleted extends SpotsState {} // NUEVO: Estado de borrado exitoso
class SpotError extends SpotsState {
  final String message;
  SpotError(this.message);
}

// --- BLOC ---
@injectable
class SpotsBloc extends Bloc<SpotsEvent, SpotsState> {
  final ISpotRepository _spotRepository;
  StreamSubscription? _spotsSubscription;

  SpotsBloc(this._spotRepository) : super(SpotsInitial()) {
    
    on<LoadSpots>((event, emit) {
      emit(SpotsLoading());
      _spotsSubscription?.cancel();
      _spotsSubscription = _spotRepository.getSpots().listen(
        (spots) => add(UpdateSpotsList(spots)),
        onError: (error) => add(UpdateSpotsList([])),
      );
    });

    on<UpdateSpotsList>((event, emit) {
      emit(SpotsLoaded(event.spots));
    });

    on<CreateSpotEvent>((event, emit) async {
      emit(SpotsLoading()); 
      try {
        await _spotRepository.createSpot(
          title: event.title,
          description: event.description,
          category: event.category,
          lat: event.lat,
          lng: event.lng,
          imageFile: event.image,
          userId: event.userId,
        );
        emit(SpotOperationSuccess());
        add(LoadSpots()); // Recargar
      } catch (e) {
        emit(SpotError(e.toString()));
      }
    });

// ... dentro del constructor del Bloc
    on<UpdateSpotEvent>((event, emit) async {
      emit(SpotsLoading());
      try {
        await _spotRepository.updateSpot(
          spotId: event.spotId,
          title: event.title,
          description: event.description,
          category: event.category,
          newImageFile: event.newImage,
        );
        emit(SpotUpdated());
        add(LoadSpots()); // Recargar lista
      } catch (e) {
        emit(SpotError("Error al actualizar: $e"));
      }
    });

    // NUEVO: Lógica de borrado
    on<DeleteSpotEvent>((event, emit) async {
      // No emitimos Loading global para no borrar el mapa, manejamos feedback visual en la UI
      try {
        await _spotRepository.deleteSpot(event.spotId);
        emit(SpotDeleted());
        // No hace falta recargar manual, el Stream de Firestore lo hará solo
      } catch (e) {
        emit(SpotError("No se pudo borrar: $e"));
      }
    });


    on<ToggleLikeEvent>((event, emit) async {
      // No emitimos Loading para que sea instantáneo visualmente (Optimistic UI)
      try {
        await _spotRepository.toggleLike(spotId: event.spotId, userId: event.userId);
        // No hace falta recargar, el Stream de Firestore actualizará la UI solo
      } catch (e) {
        emit(SpotError("Error al dar like"));
      }
    });
  }


  @override
  Future<void> close() {
    _spotsSubscription?.cancel();
    return super.close();
  }
}