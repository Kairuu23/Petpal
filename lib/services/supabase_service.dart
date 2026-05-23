import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();
  static final client = Supabase.instance.client;

  // Auth helpers
    static Future<AuthResponse> signUp(String email, String password) =>
      client.auth.signUp(email: email, password: password);

  static Future<AuthResponse> signIn(String email, String password) =>
      client.auth.signInWithPassword(email: email, password: password);

  static User? currentUser() => client.auth.currentUser;

  // Generic helpers (examples)
  static Future<List<Map<String, dynamic>>> getPets(String userId) async {
    final res = await client
        .from('pets')
        .select()
        .eq('owner_id', userId)
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<Map<String, dynamic>> insertPet(Map<String, dynamic> payload) async {
    final res = await client.from('pets').insert(payload).select().single();
    return Map<String, dynamic>.from(res);
  }

  static Future<List<Map<String, dynamic>>> getAppointments(String userId) async {
    final res = await client
        .from('appointments')
        .select()
        .eq('user_id', userId)
        .order('date_time', ascending: true);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<Map<String, dynamic>> insertAppointment(Map<String, dynamic> payload) async {
    final res = await client.from('appointments').insert(payload).select().single();
    return Map<String, dynamic>.from(res);
  }

  static Future<List<Map<String, dynamic>>> getReminders(String userId) async {
    final res = await client
        .from('reminders')
        .select()
        .eq('owner_id', userId)
        .order('scheduled_at', ascending: true);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<Map<String, dynamic>> insertReminder(Map<String, dynamic> payload) async {
    final res = await client.from('reminders').insert(payload).select().single();
    return Map<String, dynamic>.from(res);
  }

  static Future<void> markReminderDelivered(int id) async {
    await client.from('reminders').update({'delivered': true}).eq('id', id);
  }
}
