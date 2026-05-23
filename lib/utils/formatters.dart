import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models.dart';

String serviceLabel(ServiceType service) {
  switch (service) {
    case ServiceType.vet:
      return 'Vet';
    case ServiceType.grooming:
      return 'Grooming';
  }
}

String appointmentStatusLabel(AppointmentStatus status) {
  switch (status) {
    case AppointmentStatus.pending:
      return 'Pending';
    case AppointmentStatus.approved:
      return 'Approved';
    case AppointmentStatus.rejected:
      return 'Rejected';
    case AppointmentStatus.canceled:
      return 'Canceled';
    case AppointmentStatus.completed:
      return 'Completed';
  }
}

String historyTypeLabel(HistoryType type) {
  switch (type) {
    case HistoryType.medical:
      return 'Medical';
    case HistoryType.grooming:
      return 'Grooming';
  }
}

String formatDateTime(DateTime dateTime) {
  return DateFormat('MMM d, yyyy - h:mm a').format(dateTime);
}

String formatDate(DateTime dateTime) {
  return DateFormat('MMM d, yyyy').format(dateTime);
}

String formatTimeOfDay(TimeOfDay time) {
  final now = DateTime.now();
  final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
  return DateFormat('h:mm a').format(dt);
}
