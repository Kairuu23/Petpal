enum UserRole { user, admin }

class AppUser {
  AppUser({
    required this.id,
    required this.email,
    required this.password,
    required this.role,
  });

  final String id;
  final String email;
  final String password;
  final UserRole role;
}

enum ServiceType { vet, grooming }

enum AppointmentStatus { pending, approved, rejected, canceled, completed }

class Appointment {
  Appointment({
    required this.id,
    required this.userId,
    this.petId,
    required this.service,
    required this.clinic,
    required this.dateTime,
    required this.status,
    this.notes,
  });

  final String id;
  final String userId;
  final String? petId;
  ServiceType service;
  String clinic;
  DateTime dateTime;
  AppointmentStatus status;
  String? notes;
}

class Pet {
  Pet({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.age,
    this.breed,
    this.imagePath,
    this.notes,
  });

  final String id;
  final String ownerId;
  String name;
  int age;
  String? breed;
  String? imagePath;
  String? notes;
}

enum HistoryType { medical, grooming }

class HistoryRecord {
  HistoryRecord({
    required this.id,
    required this.ownerId,
    required this.type,
    required this.title,
    required this.dateTime,
    this.notes,
  });

  final String id;
  final String ownerId;
  final HistoryType type;
  final String title;
  final DateTime dateTime;
  final String? notes;
}

class Reminder {
  Reminder({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.delivered,
  });

  final int id;
  final String ownerId;
  final String title;
  final String body;
  final DateTime scheduledAt;
  bool delivered;
}
