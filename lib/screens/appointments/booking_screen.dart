import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_state.dart';
import '../../models.dart';
import '../../utils/formatters.dart';
import '../../widgets/centered_constrained.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const String _defaultClinic = 'Main Clinic';
  ServiceType _service = ServiceType.vet;
  String? _selectedPetId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final _notesController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book appointment')),
      body: SafeArea(
        child: CenteredConstrained(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Consumer<AppState>(
                  builder: (context, appState, _) {
                    final pets = appState.petsForCurrentUser;
                    if (pets.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: Text('Add a pet first to book an appointment.'),
                      );
                    }
                    _selectedPetId ??= pets.first.id;
                    return DropdownButtonFormField<String>(
                      value: _selectedPetId,
                      decoration: const InputDecoration(labelText: 'Pet'),
                      items: pets
                          .map(
                            (pet) => DropdownMenuItem(
                              value: pet.id,
                              child: Text(pet.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _selectedPetId = value),
                    );
                  },
                ),
                DropdownButtonFormField<ServiceType>(
                  initialValue: _service,
                  decoration: const InputDecoration(labelText: 'Service'),
                  items: ServiceType.values
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(serviceLabel(type)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _service = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                _PickerRow(
                  label: 'Date',
                  value: _selectedDate == null ? 'Select date' : formatDate(_selectedDate!),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 16),
                _PickerRow(
                  label: 'Time',
                  value: _selectedTime == null
                      ? 'Select time'
                      : formatTimeOfDay(_selectedTime!),
                  onTap: _pickTime,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Notes (optional)'),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isSaving ? null : _submit,
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Confirm booking'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final initialDate = _selectedDate ?? DateTime.now().add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _submit() async {
    if (_selectedPetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a pet.')),
      );
      return;
    }
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date and time.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final date = _selectedDate!;
    final time = _selectedTime!;
    final dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);

    final error = await context.read<AppState>().bookAppointment(
          service: _service,
          clinic: _defaultClinic,
          petId: _selectedPetId!,
          dateTime: dateTime,
          notes: _notesController.text,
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
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Booking confirmed'),
        content: const Text('Your appointment has been scheduled.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
        Expanded(
          flex: 4,
          child: OutlinedButton(
            onPressed: onTap,
            child: Text(value),
          ),
        ),
      ],
    );
  }
}
