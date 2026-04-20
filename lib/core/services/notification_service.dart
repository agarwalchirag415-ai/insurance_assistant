import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/client.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  Future<void> init() async {
    if (!isSupported || _initialized) return;
    try {
      tz.initializeTimeZones();
      const init = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        ),
      );
      await _plugin.initialize(init);
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  Future<void> requestPermissions() async {
    if (!_initialized) return;
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    } else if (Platform.isIOS || Platform.isMacOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await ios?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  Future<void> scheduleDailyDigest({
    required int hour,
    required int actionCount,
  }) async {
    if (!_initialized) return;
    const id = 1001;
    await _plugin.cancel(id);
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
    if (next.isBefore(now)) next = next.add(const Duration(days: 1));

    await _plugin.zonedSchedule(
      id,
      'Today\'s Smart Actions',
      actionCount == 0
          ? 'No urgent actions today.'
          : '$actionCount priority action(s) lined up.',
      next,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_digest',
          'Daily Digest',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleRenewalReminders(List<Client> clients) async {
    if (!_initialized) return;
    final now = tz.TZDateTime.now(tz.local);
    for (final c in clients) {
      if (c.daysUntilRenewal < 0 || c.daysUntilRenewal > 30) continue;
      final id = c.id.hashCode & 0x7fffffff;
      await _plugin.cancel(id);
      var when = tz.TZDateTime(
        tz.local,
        c.renewalDate.year,
        c.renewalDate.month,
        c.renewalDate.day,
        9,
      ).subtract(const Duration(days: 1));
      if (when.isBefore(now)) continue;
      await _plugin.zonedSchedule(
        id,
        'Renewal due tomorrow',
        '${c.name} – ${c.policyName} renewal is due tomorrow.',
        when,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'renewal_reminder',
            'Renewal Reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }
}
