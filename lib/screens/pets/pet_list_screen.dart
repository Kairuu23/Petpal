import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_state.dart';
import '../../models.dart';
import 'add_edit_pet_screen.dart';

class PetListScreen extends StatelessWidget {
  const PetListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final pets = appState.petsForCurrentUser;
        return Scaffold(
          body: pets.isEmpty
              ? _EmptyPetState(onAdd: () => _openAddPet(context))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: pets.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final pet = pets[index];
                    return _PetCard(
                      pet: pet,
                      onEdit: () => _openEditPet(context, pet),
                      onDelete: () => _deletePet(context, pet),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddPet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add pet'),
          ),
        );
      },
    );
  }

  void _openAddPet(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddEditPetScreen()),
    );
  }

  void _openEditPet(BuildContext context, Pet pet) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddEditPetScreen(pet: pet)),
    );
  }

  Future<void> _deletePet(BuildContext context, Pet pet) async {
    final error = await context.read<AppState>().deletePet(pet);
    if (error == null || !context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error)),
    );
  }
}

class _EmptyPetState extends StatelessWidget {
  const _EmptyPetState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.pets, size: 48),
            const SizedBox(height: 12),
            Text(
              'No pets yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text('Add your first pet to get started.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add pet'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.pet, required this.onEdit, required this.onDelete});

  final Pet pet;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.pets)),
        title: Text(pet.name),
        subtitle: Text(_buildSubtitle(pet)),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              onEdit();
            } else if (value == 'delete') {
              onDelete();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
        onTap: onEdit,
      ),
    );
  }

  String _buildSubtitle(Pet pet) {
    final details = <String>['Age: ${pet.age}'];
    if (pet.breed != null && pet.breed!.isNotEmpty) {
      details.insert(0, 'Breed: ${pet.breed}');
    }
    return details.join(' • ');
  }
}
