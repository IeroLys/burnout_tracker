import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../data/models/app_notification.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<bool> canScheduleExactAlarms() async {
    // Проверяем, есть ли разрешение на точные будильники
    final status = await Permission.scheduleExactAlarm.status;
    return status.isGranted;
  }

  Future<void> openExactAlarmSettings() async {
    // Открываем настройки системы для разрешения точных будильников
    await openAppSettings();
  }

  Future<void> scheduleNotification(AppNotification notification) async {
    if (!notification.enabled) return;

    final timeParts = notification.time.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final tzScheduledTime = tz.TZDateTime.from(scheduledDate, tz.local);

    try {
      await _plugin.zonedSchedule(
        notification.id.hashCode,
        'InBalance',
        notification.message,
        tzScheduledTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'checkin_reminder',
            'Check-in Reminders',
            channelDescription: 'Reminders for daily check-ins',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      // Fallback на неточный режим
      try {
        await _plugin.zonedSchedule(
          notification.id.hashCode,
          'InBalance',
          notification.message,
          tzScheduledTime,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'checkin_reminder',
              'Check-in Reminders',
              channelDescription: 'Reminders for daily check-ins',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {
        // Если совсем не работает — молча пропускаем
      }
    }
  }

    // ✅ Тестовое уведомление (приходит через 5 секунд)
    Future<void> sendTestNotification() async {
    final hasNotifPermission = await requestPermission();
    if (!hasNotifPermission) {
      debugPrint("❌ Разрешение на уведомления не получено!");
      return;
    }

    final testTime = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5));
    debugPrint("⏰ Планируем тестовое уведомление на: ${testTime.toString()}");

    try {
      await _plugin.zonedSchedule(
        99999, 
        'InBalance Test',
        'Это тестовое уведомление! 🎉 Проверь настройки.',
        testTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'test_channel',
            'Test Notifications',
            channelDescription: 'Channel for test notifications',
            importance: Importance.max, // <-- Максимальная важность
            priority: Priority.max,     // <-- Максимальный приоритет
            playSound: true,
            enableVibration: true,
            category: AndroidNotificationCategory.alarm, // <-- Ведет себя как будильник, пробивает тишину
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      debugPrint("✅ Тестовое уведомление успешно запланировано!");
    } catch (e) {
      debugPrint("❌ Ошибка при планировании тестового уведомления: $e");
    }
  }

  Future<void> cancelNotification(String id) async {
    await _plugin.cancel(id.hashCode);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> rescheduleAll(List<AppNotification> notifications) async {
    await cancelAll();
    for (final n in notifications) {
      if (n.enabled) {
        await scheduleNotification(n);
      }
    }
  }
}