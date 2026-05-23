import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_state.dart';
import '../../models.dart';
import '../../utils/formatters.dart';
import 'appointment_details_screen.dart';
import 'booking_screen.dart';

class AppointmentListScreen extends StatelessWidget {
  const AppointmentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final appointments = appState.appointmentsForCurrentUser;
        return Scaffold(
          body: appointments.isEmpty
              ? _EmptyAppointmentState(onBook: () => _openBooking(context))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: appointments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final appt = appointments[index];
                    return Card(
                      child: ListTile(
                        title: Text('${serviceLabel(appt.service)} appointment'),
                        subtitle: Text('${appt.clinic} • ${formatDateTime(appt.dateTime)}'),
                        trailing: _StatusChip(status: appt.status),
                        onTap: () => _openDetails(context, appt),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openBooking(context),
            icon: const Icon(Icons.add),
            label: const Text('Book'),
          ),
        );
      },
    );
  }

  void _openBooking(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BookingScreen()),
    );
  }

  void _openDetails(BuildContext context, Appointment appointment) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AppointmentDetailsScreen(appointment: appointment)),
    );
  }
}

class _EmptyAppointmentState extends StatelessWidget {
  const _EmptyAppointmentState({required this.onBook});

  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_available, size: 48),
            const SizedBox(height: 12),
            Text(
              'No appointments yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text('Book a vet or grooming slot.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onBook,
              icon: const Icon(Icons.add),
              label: const Text('Book appointment'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      AppointmentStatus.pending => Colors.orange,
      AppointmentStatus.approved => Colors.green,
      AppointmentStatus.rejected => Colors.red,
      AppointmentStatus.canceled => Colors.grey,
      AppointmentStatus.completed => Colors.blueGrey,
    };

    return Chip(
      label: Text(appointmentStatusLabel(status)),
      backgroundColor: color.withOpacity(0.12),
      labelStyle: TextStyle(color: color.shade700),
    );
  }
}
