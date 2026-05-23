import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../app_state.dart';
import '../../models.dart';
import '../../widgets/centered_constrained.dart';

class AddEditPetScreen extends StatefulWidget {
  const AddEditPetScreen({super.key, this.pet});

  final Pet? pet;

  @override
  State<AddEditPetScreen> createState() => _AddEditPetScreenState();
}

class _AddEditPetScreenState extends State<AddEditPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _breedController = TextEditingController();
  final _notesController = TextEditingController();
  String? _imagePath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final pet = widget.pet;
    if (pet != null) {
      _nameController.text = pet.name;
      _ageController.text = pet.age.toString();
      _breedController.text = pet.breed ?? '';
      _notesController.text = pet.notes ?? '';
      _imagePath = pet.imagePath;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _breedController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.pet != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Pet' : 'Add Pet')),
      body: SafeArea(
        child: CenteredConstrained(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ImagePickerCard(
                    imagePath: _imagePath,
                    onPick: _pickImage,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Pet name'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Pet name is required.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Age is required.';
                      }
                      final parsed = int.tryParse(value);
                      if (parsed == null || parsed < 0) {
                        return 'Age must be a valid number.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _breedController,
                    decoration: const InputDecoration(labelText: 'Breed'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(labelText: 'Notes (optional)'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _isSaving ? null : _savePet,
                    child: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isEditing ? 'Save changes' : 'Add pet'),
                  ),
                  if (isEditing) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024);
    if (image == null) {
      return;
    }
    setState(() => _imagePath = image.path);
  }

  Future<void> _savePet() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    setState(() => _isSaving = true);
    final appState = context.read<AppState>();
    final age = int.parse(_ageController.text);

    final error = widget.pet == null
        ? await appState.addPet(
            name: _nameController.text,
            age: age,
            breed: _breedController.text,
            notes: _notesController.text,
            imagePath: _imagePath,
          )
        : await appState.updatePet(
            widget.pet!,
            name: _nameController.text,
            age: age,
            breed: _breedController.text,
            notes: _notesController.text,
            imagePath: _imagePath,
          );

    setState(() => _isSaving = false);

    if (error != null) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }
}

class _ImagePickerCard extends StatelessWidget {
  const _ImagePickerCard({required this.imagePath, required this.onPick});

  final String? imagePath;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onPick,
        child: SizedBox(
          height: 160,
          child: Center(
            child: imagePath == null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.camera_alt),
                      SizedBox(height: 8),
                      Text('Tap to upload pet photo'),
                    ],
                  )
                : _ImagePreview(imagePath: imagePath!),
          ),
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Image.network(imagePath, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
    }
    return Image.file(
      File(imagePath),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }
}
