import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:urbanxplorers/features/auth/domain/entities/spot_entity.dart';
import 'package:urbanxplorers/features/auth/presentation/bloc/spots_bloc.dart';
import 'package:urbanxplorers/injection.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  
  // Posición inicial default (CDMX)
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(19.432608, -99.133209),
    zoom: 14.0,
  );

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  // Permisos y GPS
  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    final position = await Geolocator.getCurrentPosition();
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(
        target: LatLng(position.latitude, position.longitude),
        zoom: 16,
      ),
    ));
  }

  // Lógica para convertir Entidades -> Marcadores de Google
  Set<Marker> _buildMarkers(List<SpotEntity> spots) {
    return spots.map((spot) {
      return Marker(
        markerId: MarkerId(spot.id),
        position: LatLng(spot.latitude, spot.longitude),
        infoWindow: InfoWindow(
          title: spot.title,
          snippet: spot.category.toUpperCase(),
        ),
        // Colores según categoría (Innovación visual)
        icon: BitmapDescriptor.defaultMarkerWithHue(
          _getHueForCategory(spot.category),
        ),
      );
    }).toSet();
  }

  double _getHueForCategory(String category) {
    switch (category) {
      case 'park': return BitmapDescriptor.hueGreen;
      case 'museum': return BitmapDescriptor.hueViolet;
      case 'food': return BitmapDescriptor.hueOrange;
      default: return BitmapDescriptor.hueAzure;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Inyectamos el Bloc y cargamos los datos al iniciar
    return BlocProvider(
      create: (context) => getIt<SpotsBloc>()..add(LoadSpots()),
      child: Scaffold(
        body: Stack(
          children: [
            // 2. BlocBuilder redibuja el mapa cuando llegan nuevos spots
            BlocBuilder<SpotsBloc, SpotsState>(
              builder: (context, state) {
                Set<Marker> markers = {};
                
                if (state is SpotsLoaded) {
                  markers = _buildMarkers(state.spots);
                }

                return GoogleMap(
                  mapType: MapType.normal,
                  initialCameraPosition: _initialPosition,
                  markers: markers, // <--- Aquí inyectamos los pines
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  onMapCreated: (GoogleMapController controller) {
                    _controller.complete(controller);
                  },
                );
              },
            ),

            // Barra Superior Flotante
            Positioned(
              top: 50,
              left: 20,
              right: 20,
              child: _buildSearchBar(),
            ),
          ],
        ),
        
        // Botones de acción
        floatingActionButton: _buildFloatingButtons(context),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 10),
          const Text("Explora tu ciudad...", style: TextStyle(color: Colors.grey)),
          const Spacer(),
          CircleAvatar(
            backgroundColor: Colors.blue.shade100,
            child: const Icon(Icons.person, color: Colors.blue),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingButtons(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FloatingActionButton(
          heroTag: 'gps_btn',
          onPressed: _determinePosition,
          backgroundColor: Colors.white,
          child: const Icon(Icons.my_location, color: Colors.blue),
        ),
        const SizedBox(height: 16),
        FloatingActionButton.extended(
          heroTag: 'add_btn',
          onPressed: () async {
            final GoogleMapController controller = await _controller.future;
            final region = await controller.getVisibleRegion();
            final centerLat = (region.northeast.latitude + region.southwest.latitude) / 2;
            final centerLng = (region.northeast.longitude + region.southwest.longitude) / 2;

            if (context.mounted) {
              context.push('/add-spot?lat=$centerLat&lng=$centerLng');
            }
          },
          label: const Text('Agregar Lugar'),
          icon: const Icon(Icons.add_location_alt),
          backgroundColor: const Color(0xFF0066FF),
        ),
      ],
    );
  }
}