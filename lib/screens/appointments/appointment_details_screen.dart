import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_state.dart';
import '../../models.dart';
import '../../utils/formatters.dart';

class AppointmentDetailsScreen extends StatelessWidget {
  const AppointmentDetailsScreen({super.key, required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final status = appointment.status;
    return Scaffold(
      appBar: AppBar(title: const Text('Appointment details')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              serviceLabel(appointment.service),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text('Clinic: ${appointment.clinic}'),
            const SizedBox(height: 6),
            Text('Status: ${appointmentStatusLabel(status)}'),
            const SizedBox(height: 8),
            Text('Scheduled for ${formatDateTime(appointment.dateTime)}'),
            if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Notes: ${appointment.notes}'),
            ],
            const Spacer(),
            FilledButton.icon(
              onPressed: status == AppointmentStatus.completed
                  ? null
                  : () => _confirmCancel(context, appState),
              icon: const Icon(Icons.cancel),
              label: const Text('Cancel appointment'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, AppState appState) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel appointment'),
        content: const Text('Are you sure you want to cancel this appointment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes, cancel'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    final error = await appState.cancelAppointment(appointment);
    if (error != null) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pop();
  }
}
