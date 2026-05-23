import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_state.dart';
import '../../utils/formatters.dart';
import 'add_reminder_screen.dart';

class ReminderListScreen extends StatelessWidget {
  const ReminderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final reminders = appState.remindersForCurrentUser();
        return Scaffold(
          body: reminders.isEmpty
              ? _EmptyReminderState(onAdd: () => _openAdd(context))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: reminders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final reminder = reminders[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.notifications),
                        title: Text(reminder.title),
                        subtitle: Text(formatDateTime(reminder.scheduledAt)),
                        trailing: _ReminderStatusChip(delivered: reminder.delivered),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAdd(context),
            icon: const Icon(Icons.add),
            label: const Text('Add reminder'),
          ),
        );
      },
    );
  }

  void _openAdd(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddReminderScreen()),
    );
  }
}

class _ReminderStatusChip extends StatelessWidget {
  const _ReminderStatusChip({required this.delivered});

  final bool delivered;

  @override
  Widget build(BuildContext context) {
    final color = delivered ? Colors.green : Colors.orange;
    return Chip(
      label: Text(delivered ? 'Delivered' : 'Scheduled'),
      backgroundColor: color.withOpacity(0.12),
      labelStyle: TextStyle(color: color.shade700),
    );
  }
}

class _EmptyReminderState extends StatelessWidget {
  const _EmptyReminderState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.notifications, size: 48),
            const SizedBox(height: 12),
            Text(
              'No reminders scheduled',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text('Schedule vaccination or grooming reminders.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add reminder'),
            ),
          ],
        ),
      ),
    );
  }
}
