import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_state.dart';
import '../../models.dart';
import '../../utils/formatters.dart';

class BookingManagementScreen extends StatefulWidget {
  const BookingManagementScreen({super.key});

  @override
  State<BookingManagementScreen> createState() => _BookingManagementScreenState();
}

class _BookingManagementScreenState extends State<BookingManagementScreen> {
  static const int _pageSize = 8;
  final _searchController = TextEditingController();
  AppointmentStatus? _statusFilter;
  int _pageIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final appointments = appState.allAppointments;
        final query = _searchController.text.trim().toLowerCase();
        final filtered = appointments.where((appt) {
          if (_statusFilter != null && appt.status != _statusFilter) {
            return false;
          }
          if (query.isEmpty) {
            return true;
          }
            final ownerEmail = appState.ownerEmailFor(appt.userId).toLowerCase();
            final petName = appState.petNameForId(appt.petId).toLowerCase();
          final service = serviceLabel(appt.service).toLowerCase();
          final status = appointmentStatusLabel(appt.status).toLowerCase();
          return appt.id.toLowerCase().contains(query) ||
              ownerEmail.contains(query) ||
              petName.contains(query) ||
              service.contains(query) ||
              status.contains(query) ||
              appt.clinic.toLowerCase().contains(query) ||
              (appt.notes ?? '').toLowerCase().contains(query);
        }).toList();

        final totalPages = (filtered.length / _pageSize).ceil().clamp(1, 9999);
        if (_pageIndex >= totalPages) {
          _pageIndex = totalPages - 1;
        }
        final start = _pageIndex * _pageSize;
        final pageItems = filtered.skip(start).take(_pageSize).toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Booking management')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Search bookings',
                    hintText: 'ID, email, service, status',
                  ),
                  onChanged: (_) => setState(() => _pageIndex = 0),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() {
                        _statusFilter = null;
                        _pageIndex = 0;
                      }),
                    ),
                    ...AppointmentStatus.values.map(
                      (status) => ChoiceChip(
                        label: Text(appointmentStatusLabel(status)),
                        selected: _statusFilter == status,
                        onSelected: (_) => setState(() {
                          _statusFilter = status;
                          _pageIndex = 0;
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  const Expanded(child: Center(child: Text('No bookings match this filter.')))
                else
                  Expanded(
                    child: Card(
                      child: Scrollbar(
                        thumbVisibility: true,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(12),
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columnSpacing: 18,
                            columns: const [
                              DataColumn(label: Text('Booking ID')),
                              DataColumn(label: Text('Owner Email')),
                              DataColumn(label: Text('Pet Name')),
                              DataColumn(label: Text('Service')),
                              DataColumn(label: Text('Date/Time')),
                              DataColumn(label: Text('Status')),
                              DataColumn(label: Text('Actions')),
                            ],
                            rows: pageItems
                                .map(
                                  (appt) => DataRow(
                                    cells: [
                                      DataCell(Text(_shortId(appt.id))),
                                      DataCell(Text(appState.ownerEmailFor(appt.userId))),
                                      DataCell(Text(appState.petNameForId(appt.petId))),
                                      DataCell(Text(serviceLabel(appt.service))),
                                      DataCell(Text(formatDateTime(appt.dateTime))),
                                      DataCell(_StatusPill(status: appt.status)),
                                      DataCell(_AdminActions(appointment: appt)),
                                    ],
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                if (filtered.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('Page ${_pageIndex + 1} of $totalPages'),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: _pageIndex == 0
                            ? null
                            : () => setState(() => _pageIndex -= 1),
                        child: const Text('Prev'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _pageIndex + 1 >= totalPages
                            ? null
                            : () => setState(() => _pageIndex += 1),
                        child: const Text('Next'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _shortId(String value) {
  if (value.length <= 8) {
    return value.toUpperCase();
  }
  return value.substring(0, 8).toUpperCase();
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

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

class _AdminActions extends StatelessWidget {
  const _AdminActions({required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final actions = _actionsForStatus(appointment.status);
    return PopupMenuButton<String>(
      onSelected: (value) => _handleAction(context, value),
      itemBuilder: (context) => actions
          .map(
            (action) => PopupMenuItem(
              value: action.value,
              child: Text(action.label),
            ),
          )
          .toList(),
      child: const Text('Manage'),
    );
  }

  Future<void> _handleAction(BuildContext context, String value) async {
    final appState = context.read<AppState>();
    switch (value) {
      case 'approve':
        final approveError = await appState.approveAppointment(appointment);
        if (approveError != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(approveError)),
          );
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Appointment approved.')),
          );
        }
        return;
      case 'reject':
        final rejectError = await appState.rejectAppointment(appointment);
        if (rejectError != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(rejectError)),
          );
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Appointment rejected.')),
          );
        }
        return;
      case 'delete':
        final deleteError = await appState.deleteAppointment(appointment);
        if (deleteError != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(deleteError)),
          );
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Appointment deleted.')),
          );
        }
        return;
      case 'reschedule':
        final date = await showDatePicker(
          context: context,
          initialDate: appointment.dateTime,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (date == null) {
          return;
        }
        if (!context.mounted) {
          return;
        }
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(appointment.dateTime),
        );
        if (time == null) {
          return;
        }
        final newDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        final error = await appState.rescheduleAppointment(appointment, newDateTime);
        if (error != null) {
          if (!context.mounted) {
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error)),
          );
          return;
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Appointment rescheduled.')),
          );
        }
        return;
      case 'cancel':
        final cancelError = await appState.cancelAppointment(appointment);
        if (cancelError != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(cancelError)),
          );
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Appointment canceled.')),
          );
        }
        return;
    }
  }

  List<_ActionItem> _actionsForStatus(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return const [
          _ActionItem('approve', 'Approve'),
          _ActionItem('reject', 'Reject'),
          _ActionItem('reschedule', 'Reschedule'),
          _ActionItem('delete', 'Delete'),
        ];
      case AppointmentStatus.approved:
        return const [
          _ActionItem('cancel', 'Cancel'),
          _ActionItem('reschedule', 'Reschedule'),
          _ActionItem('delete', 'Delete'),
        ];
      case AppointmentStatus.rejected:
      case AppointmentStatus.canceled:
      case AppointmentStatus.completed:
        return const [
          _ActionItem('delete', 'Delete'),
        ];
    }
  }
}

class _ActionItem {
  const _ActionItem(this.value, this.label);

  final String value;
  final String label;
}
