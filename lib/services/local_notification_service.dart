import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:local_timezone/local_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationService {
  LocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tzdata.initializeTimeZones();
    final timezoneName = LocalTimezone.getTimeZoneName();
    tz.setLocalLocation(tz.getLocation(timezoneName));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _initialized = true;
  }

  Future<void> schedule({
    required int id,
    required String targetTitle,
    required DateTime scheduledAt,
    String? repeatRule,
  }) async {
    await initialize();
    if (!scheduledAt.isAfter(DateTime.now())) {
      throw ArgumentError.value(
        scheduledAt,
        'scheduledAt',
        'Reminder time must be in the future.',
      );
    }

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final permissionGranted = await android?.requestNotificationsPermission();
    if (permissionGranted == false) {
      throw StateError(
        'Notification permission was not granted. Enable notifications in Android settings.',
      );
    }

    final matchComponents = switch (repeatRule) {
      'daily' => DateTimeComponents.time,
      'weekly' => DateTimeComponents.dayOfWeekAndTime,
      _ => null,
    };

    await _plugin.zonedSchedule(
      id: id,
      title: 'Study Planner reminder',
      body: 'It is time for: $targetTitle',
      scheduledDate: tz.TZDateTime.from(scheduledAt, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'study_planner_reminders',
          'Study reminders',
          channelDescription: 'Reminders for study tasks and exams.',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: matchComponents,
    );
  }

  Future<void> cancel(int id) => _plugin.cancel(id: id);
}
