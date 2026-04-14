import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        if (details.actionId == 'mark_paid') {
          debugPrint('User marked as paid from notification!');
        }
      },
    );

    final androidPlugin =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    // 1. طلب صلاحية الإشعارات العادية
    await androidPlugin?.requestNotificationsPermission();

    // 2. 🚀 طلب صلاحية المنبهات الدقيقة (مهمة جداً للأندرويد الحديث عشان يرن في وقته)
    await androidPlugin?.requestExactAlarmsPermission();

    tz_data.initializeTimeZones();

    try {
      final dynamic localTz = await FlutterTimezone.getLocalTimezone();
      final String timeZoneName = localTz is String ? localTz : localTz.name;
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      debugPrint('⚠️ Could not get local timezone.');
    }
  }

  static Future<void> scheduleSubscriptionReminder({
    required int id,
    required String title,
    required String body,
    required DateTime exactNotificationTime,
  }) async {
    // حماية من الأوقات الماضية
    if (exactNotificationTime.isBefore(DateTime.now())) {
      debugPrint('⚠️ Cannot schedule in the past');
      return;
    }

    // 🧠 الخدعة العبقرية المانعة لأخطاء التوقيت:
    // نحسب الفرق بين "دلوقتي" والوقت اللي العميل اختاره (بالثواني)
    final Duration timeDifference =
        exactNotificationTime.difference(DateTime.now());

    // ونضيف الفرق ده على توقيت النظام، كده هيرن بالدقيقة أياً كان التوقيت إيه!
    final tz.TZDateTime scheduledTzTime =
        tz.TZDateTime.now(tz.local).add(timeDifference);

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTzTime, // ✅ الوقت المحصن ضد أعطال التوقيت
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'sub_reminders',
          'Subscription Reminders',
          importance: Importance.max,
          priority: Priority.high,
          color: Color(0xFF2ECC71),
          enableLights: true,
          actions: [
            AndroidNotificationAction('mark_paid', '✅ Mark as Paid',
                showsUserInterface: true),
            AndroidNotificationAction('remind_later', '🕒 Remind Later',
                showsUserInterface: true),
          ],
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelSubscriptionReminder(int id) async {
    await _notificationsPlugin.cancel(id);
  }
}
