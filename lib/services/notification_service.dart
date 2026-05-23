import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models.dart';
import '../routes.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _permissionsGranted = true;
  GlobalKey<NavigatorState>? _navigatorKey;
  void Function(int reminderId)? onReminderTapped;

  bool get permissionsGranted => _permissionsGranted;

  void setNavigatorKey(GlobalKey<NavigatorState> key) {
    _navigatorKey = key;
  }

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings();
    const linux = LinuxInitializationSettings(defaultActionName: 'Open');

    final settings = InitializationSettings(
      android: android,
      iOS: darwin,
      macOS: darwin,
      linux: linux,
    );

    await _plugin.initialize(settings, onDidReceiveNotificationResponse: _handleResponse);
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    final android = await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    final ios = await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    final macos = await _plugin
        .resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    _permissionsGranted = (android ?? true) && (ios ?? true) && (macos ?? true);
  }

  Future<void> scheduleReminder(Reminder reminder) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'petpal_reminders',
        'PetPal Reminders',
        channelDescription: 'Appointment and care reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
      macOS: const DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      reminder.id,
      reminder.title,
      reminder.body,
      tz.TZDateTime.from(reminder.scheduledAt, tz.local),
      details,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: reminder.id.toString(),
    );
  }

  void _handleResponse(NotificationResponse response) {
    final payload = response.payload;
    final reminderId = int.tryParse(payload ?? '');
    if (reminderId != null) {
      onReminderTapped?.call(reminderId);
    }
    _navigatorKey?.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.home,
      (route) => false,
      arguments: 3,
    );
  }
}
