import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';
import 'services/notification_service.dart';
import 'utils/formatters.dart';
import 'validators.dart';

class RegisterResult {
  const RegisterResult({required this.success, this.needsConfirmation = false, this.message});

  final bool success;
  final bool needsConfirmation;
  final String? message;

  static RegisterResult error(String message) =>
      RegisterResult(success: false, needsConfirmation: false, message: message);

  static RegisterResult ok({bool needsConfirmation = false, String? message}) =>
      RegisterResult(success: true, needsConfirmation: needsConfirmation, message: message);
}

class AppState extends ChangeNotifier {
  AppState(this._notificationService) {
    _notificationService.onReminderTapped = _handleReminderTapped;
    _hydrateCurrentUserFromSession();
  }

  final NotificationService _notificationService;
  final Map<String, List<Pet>> _petsByUserId = {};
  final List<Appointment> _appointments = [];
  final List<HistoryRecord> _historyRecords = [];
  final List<Reminder> _reminders = [];
  final Map<String, String> _ownerEmails = {};
  final Map<String, String> _petNamesById = {};

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;

  List<Pet> get petsForCurrentUser {
    final userId = _currentUser?.id;
    if (userId == null) {
      return [];
    }
    return List.unmodifiable(_petsByUserId[userId] ?? []);
  }

  String petNameForId(String? petId) =>
      petId == null ? 'Unknown' : (_petNamesById[petId] ?? 'Unknown');

  List<Appointment> get appointmentsForCurrentUser {
    final userId = _currentUser?.id;
    if (userId == null) {
      return [];
    }
    _updateAppointmentStatuses();
    final items = _appointments.where((appt) => appt.userId == userId).toList();
    items.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return items;
  }

  List<Appointment> get allAppointments {
    _updateAppointmentStatuses();
    final items = List<Appointment>.from(_appointments);
    items.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return items;
  }

  String ownerEmailFor(String userId) =>
      _ownerEmails[userId] ?? _currentUser?.email ?? userId;

  List<HistoryRecord> historyForCurrentUser(HistoryType type) {
    final userId = _currentUser?.id;
    if (userId == null) {
      return [];
    }
    final items = _historyRecords
        .where((record) => record.ownerId == userId && record.type == type)
        .toList();
    items.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return items;
  }

  List<Reminder> remindersForCurrentUser() {
    final userId = _currentUser?.id;
    if (userId == null) {
      return [];
    }
    final items = _reminders.where((reminder) => reminder.ownerId == userId).toList();
    items.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return items;
  }

  Future<RegisterResult> registerUser({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (email.trim().isEmpty) {
      return RegisterResult.error('Email is required.');
    }
    if (!isValidEmail(email)) {
      return RegisterResult.error('Invalid email format.');
    }
    if (password.isEmpty) {
      return RegisterResult.error('Password is required.');
    }
    if (!isStrongPassword(password)) {
      return RegisterResult.error('Password is too weak. Use at least 8 characters with letters and numbers.');
    }
    if (confirmPassword.isEmpty) {
      return RegisterResult.error('Confirmation is required.');
    }
    if (password != confirmPassword) {
      return RegisterResult.error('Passwords do not match.');
    }
    final normalized = normalizeEmail(email);
    final client = _supabaseClientOrNull();
    if (client == null) {
      return RegisterResult.error('Authentication service is unavailable.');
    }
    
    try {
      // ignore: avoid_print
      print('Starting registration for email: $normalized');
      final response = await client.auth.signUp(
        email: normalized,
        password: password,
      );
      
      // ignore: avoid_print
      print('SignUp response: $response');
      // ignore: avoid_print
      print('User from response: ${response.user}');
      
      final user = response.user;
      if (user != null) {
        // ignore: avoid_print
        print('User created successfully with ID: ${user.id}');
        if (response.session == null || user.emailConfirmedAt == null) {
          return RegisterResult.ok(
            needsConfirmation: true,
            message: 'Account created. Please confirm your email before logging in.',
          );
        }
        final role = await _resolveRoleForUser(user);
        _currentUser = _toAppUser(user, role: role);
        await _loadUserData();
        notifyListeners();
        return RegisterResult.ok(message: 'Account created. Please log in.');
      } else {
        // ignore: avoid_print
        print('User is null from response');
        return RegisterResult.error('Registration failed. Please try again.');
      }
    } on AuthException catch (e) {
      // ignore: avoid_print
      print('AuthException: ${e.message}');
      return RegisterResult.error(e.message);
    } catch (e) {
      // ignore: avoid_print
      print('Unexpected error: $e');
      return RegisterResult.error('An unexpected error occurred: $e');
    }
  }

  Future<String?> login({required String email, required String password}) async {
    if (email.trim().isEmpty) {
      return 'Email is required.';
    }
    if (!isValidEmail(email)) {
      return 'Invalid email format.';
    }
    if (password.isEmpty) {
      return 'Password is required.';
    }
    final normalized = normalizeEmail(email);
    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Authentication service is unavailable.';
    }

    try {
      final response = await client.auth.signInWithPassword(
        email: normalized,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        return 'Login failed. Please try again.';
      }
      final role = await _resolveRoleForUser(user);
      _currentUser = _toAppUser(user, role: role);
      await _loadUserData();
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      final message = e.message.toLowerCase();
      if (message.contains('invalid login credentials')) {
        return 'Invalid email or password.';
      }
      if (message.contains('email') && message.contains('confirm')) {
        return 'Email not confirmed. Please check your inbox.';
      }
      return e.message;
    } catch (_) {
      return 'Unable to login right now. Please try again.';
    }
  }

  Future<void> logout() async {
    final client = _supabaseClientOrNull();
    if (client != null) {
      await client.auth.signOut();
    }
    _currentUser = null;
    _petsByUserId.clear();
    _appointments.clear();
    _historyRecords.clear();
    _reminders.clear();
    notifyListeners();
  }

  Future<String?> addPet({
    required String name,
    required int age,
    String? breed,
    String? notes,
    String? imagePath,
  }) async {
    final userId = _currentUser?.id;
    if (userId == null) {
      return 'Please log in first.';
    }
    if (name.trim().isEmpty) {
      return 'Pet name is required.';
    }
    if (age < 0) {
      return 'Pet age must be a valid number.';
    }

    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Data service is unavailable.';
    }

    final payload = {
      'owner_id': userId,
      'name': name.trim(),
      'age': age,
      'breed': breed?.trim().isEmpty == true ? null : breed?.trim(),
      'notes': notes?.trim(),
      'image_path': imagePath,
    };

    try {
      final res = await client.from('pets').insert(payload).select().single().execute();
      final pet = _petFromRow(Map<String, dynamic>.from(res.data as Map), ownerIdFallback: userId);
      _petsByUserId.putIfAbsent(userId, () => []);
      _petsByUserId[userId]!.add(pet);
      notifyListeners();
      return null;
    } catch (_) {
      return 'Unable to save pet right now. Please try again.';
    }
  }

  Future<String?> updatePet(
    Pet pet, {
    required String name,
    required int age,
    String? breed,
    String? notes,
    String? imagePath,
  }) async {
    if (name.trim().isEmpty) {
      return 'Pet name is required.';
    }
    if (age < 0) {
      return 'Pet age must be a valid number.';
    }

    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Data service is unavailable.';
    }

    final payload = {
      'name': name.trim(),
      'age': age,
      'breed': breed?.trim().isEmpty == true ? null : breed?.trim(),
      'notes': notes?.trim(),
      'image_path': imagePath,
    };

    try {
      await client.from('pets').update(payload).eq('id', pet.id).execute();
      pet
        ..name = name.trim()
        ..age = age
        ..breed = breed?.trim().isEmpty == true ? null : breed?.trim()
        ..notes = notes?.trim()
        ..imagePath = imagePath;
      notifyListeners();
      return null;
    } catch (_) {
      return 'Unable to update pet right now. Please try again.';
    }
  }

  Future<String?> deletePet(Pet pet) async {
    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Data service is unavailable.';
    }
    try {
      await client.from('pets').delete().eq('id', pet.id).execute();
    } catch (_) {
      return 'Unable to delete pet right now. Please try again.';
    }
    final list = _petsByUserId[pet.ownerId];
    list?.removeWhere((item) => item.id == pet.id);
    notifyListeners();
    return null;
  }

  Future<String?> bookAppointment({
    required ServiceType service,
    required String clinic,
    required String petId,
    required DateTime dateTime,
    String? notes,
  }) async {
    final userId = _currentUser?.id;
    if (userId == null) {
      return 'Please log in first.';
    }
    if (clinic.trim().isEmpty) {
      return 'Please select a clinic.';
    }
    if (!isSlotAvailable(dateTime, service, clinic)) {
      return 'This slot is already booked.';
    }

    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Data service is unavailable.';
    }

    final payload = {
      'user_id': userId,
      'pet_id': petId,
      'service': service.name,
      'clinic': clinic.trim(),
      'date_time': dateTime.toIso8601String(),
      'status': AppointmentStatus.pending.name,
      'notes': notes?.trim(),
    };

    try {
      final res = await client.from('appointments').insert(payload).select().single().execute();
      final appointment = _appointmentFromRow(Map<String, dynamic>.from(res.data as Map), userIdFallback: userId);
      _appointments.add(appointment);
      notifyListeners();
      return null;
    } catch (_) {
      return 'Unable to save appointment right now. Please try again.';
    }
  }

  bool isSlotAvailable(DateTime dateTime, ServiceType service, String clinic, {String? ignoreId}) {
    for (final appt in _appointments) {
      if (ignoreId != null && appt.id == ignoreId) {
        continue;
      }
      if (appt.service == service &&
          appt.clinic == clinic &&
          appt.dateTime.isAtSameMomentAs(dateTime) &&
          appt.status != AppointmentStatus.canceled &&
          appt.status != AppointmentStatus.rejected) {
        return false;
      }
    }
    return true;
  }

  Future<String?> cancelAppointment(Appointment appointment) async {
    _updateAppointmentStatuses();
    if (appointment.status == AppointmentStatus.completed) {
      return 'Completed appointments cannot be canceled.';
    }

    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Data service is unavailable.';
    }
    try {
      await client
          .from('appointments')
          .update({'status': AppointmentStatus.canceled.name})
          .eq('id', appointment.id)
          .execute();
    } catch (_) {
      return 'Unable to cancel appointment right now. Please try again.';
    }

    appointment.status = AppointmentStatus.canceled;
    notifyListeners();
    return null;
  }

  Future<String?> approveAppointment(Appointment appointment) async {
    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Data service is unavailable.';
    }
    try {
      await client
          .from('appointments')
          .update({'status': AppointmentStatus.approved.name})
          .eq('id', appointment.id)
          .execute();
    } catch (_) {
      return 'Unable to approve appointment right now. Please try again.';
    }
    appointment.status = AppointmentStatus.approved;
    notifyListeners();
    return null;
  }

  Future<String?> rejectAppointment(Appointment appointment) async {
    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Data service is unavailable.';
    }
    try {
      await client
          .from('appointments')
          .update({'status': AppointmentStatus.rejected.name})
          .eq('id', appointment.id)
          .execute();
    } catch (_) {
      return 'Unable to reject appointment right now. Please try again.';
    }
    appointment.status = AppointmentStatus.rejected;
    notifyListeners();
    return null;
  }

  Future<String?> deleteAppointment(Appointment appointment) async {
    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Data service is unavailable.';
    }
    try {
      await client.from('appointments').delete().eq('id', appointment.id).execute();
    } catch (_) {
      return 'Unable to delete appointment right now. Please try again.';
    }
    _appointments.removeWhere((item) => item.id == appointment.id);
    notifyListeners();
    return null;
  }

  Future<String?> rescheduleAppointment(Appointment appointment, DateTime newDateTime) async {
    _updateAppointmentStatuses();
    if (appointment.status == AppointmentStatus.completed) {
      return 'Completed appointments cannot be rescheduled.';
    }
    if (!isSlotAvailable(newDateTime, appointment.service, appointment.clinic, ignoreId: appointment.id)) {
      return 'This slot is already booked.';
    }

    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Data service is unavailable.';
    }
    try {
      await client
          .from('appointments')
          .update({'date_time': newDateTime.toIso8601String()})
          .eq('id', appointment.id)
          .execute();
    } catch (_) {
      return 'Unable to reschedule appointment right now. Please try again.';
    }

    appointment.dateTime = newDateTime;
    notifyListeners();
    return null;
  }

  Future<String?> scheduleReminder({
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    final userId = _currentUser?.id;
    if (userId == null) {
      return 'Please log in first.';
    }
    if (scheduledAt.isBefore(DateTime.now())) {
      return 'Please pick a future time.';
    }
    if (!_notificationService.permissionsGranted) {
      return 'Notifications are disabled for this app.';
    }

    final reminder = Reminder(
      id: DateTime.now().microsecondsSinceEpoch.remainder(1000000000),
      ownerId: userId,
      title: title.trim(),
      body: body.trim(),
      scheduledAt: scheduledAt,
      delivered: false,
    );

    try {
      await _notificationService.scheduleReminder(reminder);
    } catch (_) {
      return 'Unable to schedule notification on this device.';
    }

    final client = _supabaseClientOrNull();
    if (client == null) {
      return 'Data service is unavailable.';
    }

    try {
      final res = await client
          .from('reminders')
          .insert({
            'owner_id': reminder.ownerId,
            'title': reminder.title,
            'body': reminder.body,
            'scheduled_at': reminder.scheduledAt.toIso8601String(),
            'delivered': false,
          })
          .select()
          .single()
          .execute();
      final saved = _reminderFromRow(Map<String, dynamic>.from(res.data as Map), ownerIdFallback: reminder.ownerId);
      _reminders.add(saved);
    } catch (_) {
      return 'Unable to save reminder right now. Please try again.';
    }

    notifyListeners();
    return null;
  }

  Future<void> markReminderDelivered(int id) async {
    final client = _supabaseClientOrNull();
    if (client != null) {
      try {
        await client.from('reminders').update({'delivered': true}).eq('id', id).execute();
      } catch (_) {}
    }
    for (final reminder in _reminders) {
      if (reminder.id == id) {
        reminder.delivered = true;
        notifyListeners();
        break;
      }
    }
  }

  Future<void> refreshHistory() async {
    await _loadHistoryData();
    notifyListeners();
  }

  void _updateAppointmentStatuses() {
    final now = DateTime.now();
    for (final appt in _appointments) {
      if ((appt.status == AppointmentStatus.approved || appt.status == AppointmentStatus.pending) &&
          appt.dateTime.isBefore(now)) {
        appt.status = AppointmentStatus.completed;
      }
    }
  }

  void _hydrateCurrentUserFromSession() {
    final client = _supabaseClientOrNull();
    if (client == null) {
      return;
    }
    final user = client.auth.currentUser;
    if (user == null) {
      return;
    }
    final metadataRole = _roleFromString(user.userMetadata?['role']?.toString()) ??
      _roleFromString(user.appMetadata['role']?.toString()) ??
        UserRole.user;
    _currentUser = _toAppUser(user, role: metadataRole);
    unawaited(_syncSessionUser(user));
  }

  Future<void> _loadUserData() async {
    await Future.wait([
      _loadPetsData(),
      _loadAppointmentsData(),
      _loadRemindersData(),
      _loadHistoryData(),
    ]);
    notifyListeners();
  }

  Future<void> _loadPetsData() async {
    final client = _supabaseClientOrNull();
    final userId = _currentUser?.id;
    if (client == null || userId == null) {
      return;
    }
    try {
      final res = _currentUser?.role == UserRole.admin
          ? await client.from('pets').select().execute()
          : await client.from('pets').select().eq('owner_id', userId).execute();
      if (res.data == null) {
        return;
      }
      final rows = List<Map<String, dynamic>>.from(res.data as List);
      if (_currentUser?.role == UserRole.admin) {
        _petsByUserId.clear();
        for (final row in rows) {
          final pet = _petFromRow(row, ownerIdFallback: userId);
          _petsByUserId.putIfAbsent(pet.ownerId, () => []).add(pet);
          _petNamesById[pet.id] = pet.name;
        }
      } else {
        final pets = rows.map((row) => _petFromRow(row, ownerIdFallback: userId)).toList();
        _petsByUserId[userId] = pets;
        for (final pet in pets) {
          _petNamesById[pet.id] = pet.name;
        }
      }
    } catch (_) {}
  }

  Future<void> _loadAppointmentsData() async {
    final client = _supabaseClientOrNull();
    final userId = _currentUser?.id;
    if (client == null || userId == null) {
      return;
    }
    try {
      final res = _currentUser?.role == UserRole.admin
          ? await client.from('appointments').select().execute()
          : await client.from('appointments').select().eq('user_id', userId).execute();
      if (res.data == null) {
        return;
      }
      final rows = List<Map<String, dynamic>>.from(res.data as List);
      _appointments
        ..clear()
        ..addAll(rows.map((row) => _appointmentFromRow(row, userIdFallback: userId)));
      if (_currentUser?.role == UserRole.admin) {
        await _loadOwnerEmails(_appointments.map((appt) => appt.userId).toSet());
      } else if (_currentUser != null) {
        _ownerEmails[_currentUser!.id] = _currentUser!.email;
      }
    } catch (_) {}
  }

  Future<void> _loadOwnerEmails(Set<String> userIds) async {
    final client = _supabaseClientOrNull();
    if (client == null || userIds.isEmpty) {
      return;
    }
    try {
      final res = await client.from('profiles').select('id,email').in_('id', userIds.toList()).execute();
      final data = res.data;
      if (data is List) {
        for (final row in data) {
          if (row is Map<String, dynamic>) {
            final id = row['id']?.toString();
            final email = row['email']?.toString();
            if (id != null && email != null && email.isNotEmpty) {
              _ownerEmails[id] = email;
            }
          }
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _loadRemindersData() async {
    final client = _supabaseClientOrNull();
    final userId = _currentUser?.id;
    if (client == null || userId == null) {
      return;
    }
    try {
      final res = await client.from('reminders').select().eq('owner_id', userId).execute();
      if (res.data == null) {
        return;
      }
      final rows = List<Map<String, dynamic>>.from(res.data as List);
      _reminders
        ..clear()
        ..addAll(rows.map((row) => _reminderFromRow(row, ownerIdFallback: userId)));
    } catch (_) {}
  }

  Future<void> _loadHistoryData() async {
    final client = _supabaseClientOrNull();
    final userId = _currentUser?.id;
    if (client == null || userId == null) {
      return;
    }
    try {
      final res = await client.from('history_records').select().eq('owner_id', userId).execute();
      if (res.data != null) {
        final rows = List<Map<String, dynamic>>.from(res.data as List);
        _historyRecords
          ..clear()
          ..addAll(rows.map((row) => _historyFromRow(row, ownerIdFallback: userId)));
        return;
      }
    } catch (_) {}

    // Fallback: derive history from completed appointments when no history table exists.
    _historyRecords
      ..clear()
      ..addAll(
        _appointments
            .where((appt) => appt.userId == userId && appt.status == AppointmentStatus.completed)
            .map(
              (appt) => HistoryRecord(
                id: appt.id,
                ownerId: appt.userId,
                type: appt.service == ServiceType.vet ? HistoryType.medical : HistoryType.grooming,
                title: '${serviceLabel(appt.service)} appointment at ${appt.clinic}',
                dateTime: appt.dateTime,
                notes: appt.notes,
              ),
            ),
      );
  }

  Pet _petFromRow(Map<String, dynamic> row, {required String ownerIdFallback}) {
    return Pet(
      id: (row['id'] ?? _newId()).toString(),
      ownerId: (row['owner_id'] ?? ownerIdFallback).toString(),
      name: (row['name'] ?? '').toString(),
      age: _asInt(row['age']),
      breed: row['breed']?.toString(),
      imagePath: row['image_path']?.toString(),
      notes: row['notes']?.toString(),
    );
  }

  Appointment _appointmentFromRow(Map<String, dynamic> row, {required String userIdFallback}) {
    return Appointment(
      id: (row['id'] ?? _newId()).toString(),
      userId: (row['user_id'] ?? userIdFallback).toString(),
      petId: row['pet_id']?.toString(),
      service: _serviceFromString(row['service']?.toString()),
      clinic: (row['clinic'] ?? '').toString(),
      dateTime: DateTime.tryParse((row['date_time'] ?? '').toString()) ?? DateTime.now(),
      status: _statusFromString(row['status']?.toString()),
      notes: row['notes']?.toString(),
    );
  }

  Reminder _reminderFromRow(Map<String, dynamic> row, {required String ownerIdFallback}) {
    return Reminder(
      id: _asInt(row['id']),
      ownerId: (row['owner_id'] ?? ownerIdFallback).toString(),
      title: (row['title'] ?? '').toString(),
      body: (row['body'] ?? '').toString(),
      scheduledAt: DateTime.tryParse((row['scheduled_at'] ?? '').toString()) ?? DateTime.now(),
      delivered: row['delivered'] == true,
    );
  }

  HistoryRecord _historyFromRow(Map<String, dynamic> row, {required String ownerIdFallback}) {
    final type = (row['type'] ?? '').toString().toLowerCase() == 'grooming'
        ? HistoryType.grooming
        : HistoryType.medical;
    return HistoryRecord(
      id: (row['id'] ?? _newId()).toString(),
      ownerId: (row['owner_id'] ?? ownerIdFallback).toString(),
      type: type,
      title: (row['title'] ?? '').toString(),
      dateTime: DateTime.tryParse((row['date_time'] ?? '').toString()) ?? DateTime.now(),
      notes: row['notes']?.toString(),
    );
  }

  int _asInt(dynamic value) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  ServiceType _serviceFromString(String? raw) {
    if ((raw ?? '').toLowerCase() == ServiceType.grooming.name) {
      return ServiceType.grooming;
    }
    return ServiceType.vet;
  }

  AppointmentStatus _statusFromString(String? raw) {
    switch ((raw ?? '').toLowerCase()) {
      case 'approved':
        return AppointmentStatus.approved;
      case 'rejected':
        return AppointmentStatus.rejected;
      case 'canceled':
        return AppointmentStatus.canceled;
      case 'completed':
        return AppointmentStatus.completed;
      default:
        return AppointmentStatus.pending;
    }
  }

  SupabaseClient? _supabaseClientOrNull() {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  Future<void> _syncSessionUser(User user) async {
    final role = await _resolveRoleForUser(user);
    _currentUser = _toAppUser(user, role: role);
    await _loadUserData();
    notifyListeners();
  }

  Future<UserRole> _resolveRoleForUser(User user) async {
    final metadataRole = _roleFromString(user.userMetadata?['role']?.toString()) ??
      _roleFromString(user.appMetadata['role']?.toString());
    if (metadataRole != null) {
      return metadataRole;
    }

    final client = _supabaseClientOrNull();
    if (client == null) {
      return UserRole.user;
    }

    try {
      final res = await client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .limit(1)
          .execute();
      final data = res.data;
      if (data is List && data.isNotEmpty) {
        final row = data.first;
        if (row is Map<String, dynamic>) {
          final profileRole = _roleFromString(row['role']?.toString());
          if (profileRole != null) {
            return profileRole;
          }
        }
      }
    } catch (_) {
      // Fallback is regular user when profile cannot be loaded.
    }

    return UserRole.user;
  }

  UserRole? _roleFromString(String? role) {
    switch ((role ?? '').toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'user':
        return UserRole.user;
      default:
        return null;
    }
  }

  AppUser _toAppUser(User user, {required UserRole role}) {
    final email = user.email ?? '';
    return AppUser(
      id: user.id,
      email: email,
      password: '',
      role: role,
    );
  }

  void _handleReminderTapped(int reminderId) {
    unawaited(markReminderDelivered(reminderId));
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();
}
