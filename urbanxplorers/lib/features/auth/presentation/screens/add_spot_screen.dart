import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:urbanxplorers/features/auth/presentation/bloc/spots_bloc.dart';
import 'package:urbanxplorers/injection.dart';

class AddSpotScreen extends StatefulWidget {
  final double lat;
  final double lng;

  const AddSpotScreen({super.key, required this.lat, required this.lng});

  @override
  State<AddSpotScreen> createState() => _AddSpotScreenState();
}

class _AddSpotScreenState extends State<AddSpotScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedCategory = 'park';
  File? _imageFile;
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 50); // Comprimir al 50%
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<SpotsBloc>(),
      child: BlocConsumer<SpotsBloc, SpotsState>(
        listener: (context, state) {
          if (state is SpotOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('¡Lugar agregado con éxito! 🎉')),
            );
            context.pop(); // Cerrar pantalla
          }
          if (state is SpotError) {
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          // Si está cargando (subiendo foto), mostramos loading
          if (state is SpotsLoading) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }

          return Scaffold(
            appBar: AppBar(title: const Text('Nuevo Spot')),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Área de Foto
                    GestureDetector(
                      onTap: () => _showImageSourceModal(context),
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          image: _imageFile != null 
                            ? DecorationImage(image: FileImage(_imageFile!), fit: BoxFit.cover)
                            : null,
                        ),
                        child: _imageFile == null
                            ? const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_alt, size: 50, color: Colors.grey),
                                  Text('Toca para agregar foto'),
                                ],
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Nombre del Lugar', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null,
                    ),
                    const SizedBox(height: 16),
                    
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(labelText: 'Categoría', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'park', child: Text('Parque / Naturaleza')),
                        DropdownMenuItem(value: 'museum', child: Text('Museo / Cultura')),
                        DropdownMenuItem(value: 'food', child: Text('Comida / Restaurante')),
                        DropdownMenuItem(value: 'other', child: Text('Otro')),
                      ], 
                      onChanged: (v) => setState(() => _selectedCategory = v!),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _descController,
                      decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
                      maxLines: 3,
                      validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null,
                    ),
                    const SizedBox(height: 24),
                    
                    FilledButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text('GUARDAR SPOT'),
                      style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          if (_imageFile == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('¡La foto es obligatoria! 📸')),
                            );
                            return;
                          }
                          
                          // Disparar evento
                          final userId = FirebaseAuth.instance.currentUser?.uid ?? 'anon';
                          context.read<SpotsBloc>().add(CreateSpotEvent(
                            title: _titleController.text,
                            description: _descController.text,
                            category: _selectedCategory,
                            lat: widget.lat,
                            lng: widget.lng,
                            image: _imageFile!,
                            userId: userId,
                          ));
                        }
                      },
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showImageSourceModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera),
              title: const Text('Cámara'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galería'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}