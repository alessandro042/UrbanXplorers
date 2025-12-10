import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:urbanxplorers/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:urbanxplorers/injection.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  File? _imageFile;
  final _user = getIt<AuthBloc>().state is Authenticated 
      ? (getIt<AuthBloc>().state as Authenticated).user 
      : null;

  @override
  void initState() {
    super.initState();
    // Pre-llenar con el nombre actual (o el email si no tiene nombre)
    _nameController.text = _user?.name ?? '';
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<AuthBloc>(),
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Perfil actualizado")));
            context.pop(); // Volver al perfil
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return Scaffold(
            appBar: AppBar(title: const Text("Editar Perfil")),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Avatar Gigante
                  GestureDetector(
                    onTap: isLoading ? null : _pickImage,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: _imageFile != null 
                              ? FileImage(_imageFile!) 
                              : (_user?.photoUrl != null ? NetworkImage(_user!.photoUrl!) : null) as ImageProvider?,
                          child: (_imageFile == null && _user?.photoUrl == null)
                              ? const Icon(Icons.person, size: 60, color: Colors.grey)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            backgroundColor: Theme.of(context).primaryColor,
                            radius: 18,
                            child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Nombre visible",
                      hintText: "Ej: El Explorador",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: isLoading ? null : () {
                        if (_nameController.text.trim().isEmpty) return;
                        
                        context.read<AuthBloc>().add(UpdateProfileEvent(
                          name: _nameController.text.trim(),
                          photo: _imageFile,
                        ));
                      },
                      child: isLoading 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("GUARDAR CAMBIOS"),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}