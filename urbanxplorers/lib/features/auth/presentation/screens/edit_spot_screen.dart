import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:urbanxplorers/features/auth/domain/entities/spot_entity.dart';
import 'package:urbanxplorers/features/auth/presentation/bloc/spots_bloc.dart';
import 'package:urbanxplorers/injection.dart';

class EditSpotScreen extends StatefulWidget {
  final SpotEntity spot;

  const EditSpotScreen({super.key, required this.spot});

  @override
  State<EditSpotScreen> createState() => _EditSpotScreenState();
}

class _EditSpotScreenState extends State<EditSpotScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late String _selectedCategory;
  File? _newImageFile;

  @override
  void initState() {
    super.initState();
    // Pre-llenar datos
    _titleController = TextEditingController(text: widget.spot.title);
    _descController = TextEditingController(text: widget.spot.description);
    _selectedCategory = widget.spot.category;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (picked != null) {
      setState(() => _newImageFile = File(picked.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<SpotsBloc>(),
      child: BlocConsumer<SpotsBloc, SpotsState>(
        listener: (context, state) {
          if (state is SpotUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Lugar actualizado!")));
            // Volvemos dos veces: una para cerrar edit, otra para refrescar detalle o volver al mapa
            // Lo más limpio es ir al home para refrescar todo
            context.go('/home'); 
          }
        },
        builder: (context, state) {
          if (state is SpotsLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

          return Scaffold(
            appBar: AppBar(title: const Text("Editar Lugar")),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Foto
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          image: _newImageFile != null
                              ? DecorationImage(image: FileImage(_newImageFile!), fit: BoxFit.cover)
                              // Si no hay foto nueva, mostramos la vieja de internet
                              : DecorationImage(image: CachedNetworkImageProvider(widget.spot.imageUrl), fit: BoxFit.cover),
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            color: Colors.black54,
                            child: const Text("Toca para cambiar foto", style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: "Título", border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? "Requerido" : null,
                    ),
                    const SizedBox(height: 16),
                    
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      items: const [
                        DropdownMenuItem(value: 'park', child: Text('Parque')),
                        DropdownMenuItem(value: 'museum', child: Text('Museo')),
                        DropdownMenuItem(value: 'food', child: Text('Comida')),
                        DropdownMenuItem(value: 'other', child: Text('Otro')),
                      ],
                      onChanged: (v) => setState(() => _selectedCategory = v!),
                      decoration: const InputDecoration(labelText: "Categoría", border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _descController,
                      decoration: const InputDecoration(labelText: "Descripción", border: OutlineInputBorder()),
                      maxLines: 3,
                      validator: (v) => v!.isEmpty ? "Requerido" : null,
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            context.read<SpotsBloc>().add(UpdateSpotEvent(
                              spotId: widget.spot.id,
                              title: _titleController.text,
                              description: _descController.text,
                              category: _selectedCategory,
                              newImage: _newImageFile, // Puede ser null
                            ));
                          }
                        },
                        child: const Text("GUARDAR CAMBIOS"),
                      ),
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
}