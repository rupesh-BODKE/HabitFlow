import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities.dart';

/// Schedules (and cancels) the daily local notifications that remind the
/// user about habits with a scheduled time.
///
/// Implementations must be safe to call at any time and from any platform:
/// on desktop/test hosts everything is a no-op.
abstract class ReminderScheduler {
  /// Prepares the notification channel and plugin. Idempotent.
  Future<void> initialize();

  /// Asks the OS for notification permission (Android 13+). No-op elsewhere.
  Future<void> requestPermissions();

  /// Reconciles scheduled notifications with [habits]: cancels everything
  /// previously scheduled, then schedules one daily reminder per habit that
  /// has a scheduled time — but only while [enabled] is true.
  Future<void> syncHabits(List<Habit> habits, {required bool enabled});
}

/// [ReminderScheduler] backed by `flutter_local_notifications`.
///
/// Every entry point short-circuits on non-Android platforms, which keeps
/// widget tests (run on the host) free of plugin calls. All plugin errors
/// are caught and logged: reminders are best-effort and must never break a
/// habit mutation.
class PlatformReminderScheduler implements ReminderScheduler {
  static const channelId = 'habit_reminders';
  static const channelName = 'Habit reminders';
  static const channelDescription =
      'Daily nudges for habits with a scheduled time';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final Set<int> _scheduledIds = <int>{};
  Future<void>? _initialization;

  @override
  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    if (!Platform.isAndroid) {
      return;
    }
    try {
      tz_data.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (error) {
      debugPrint('HabitFlow: timezone initialization failed: $error');
    }
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: Importance.high,
        ),
      );
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
    } catch (error) {
      debugPrint('HabitFlow: notification initialization failed: $error');
    }
  }

  @override
  Future<void> requestPermissions() async {
    if (!Platform.isAndroid) {
      return;
    }
    await initialize();
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    } catch (error) {
      debugPrint('HabitFlow: notification permission request failed: $error');
    }
  }

  @override
  Future<void> syncHabits(List<Habit> habits, {required bool enabled}) async {
    if (!Platform.isAndroid) {
      return;
    }
    await initialize();

    for (final id in _scheduledIds.toList(growable: false)) {
      try {
        await _plugin.cancel(id: id);
      } catch (error) {
        debugPrint('HabitFlow: could not cancel reminder $id: $error');
      }
    }
    _scheduledIds.clear();
    if (!enabled) {
      return;
    }

    final tz.TZDateTime now;
    try {
      now = tz.TZDateTime.now(tz.local);
    } catch (error) {
      debugPrint('HabitFlow: local timezone unavailable, skipping reminders: '
          '$error');
      return;
    }

    for (final habit in habits) {
      final time = habit.scheduledTime;
      if (time == null || habit.id <= 0) {
        continue;
      }
      try {
        await _plugin.zonedSchedule(
          id: habit.id,
          title: habit.name,
          body: 'Time for "${habit.name}" — keep the streak alive!',
          scheduledDate: _nextOccurrence(now, time),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              channelId,
              channelName,
              channelDescription: channelDescription,
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
        _scheduledIds.add(habit.id);
      } catch (error) {
        debugPrint('HabitFlow: could not schedule a reminder for '
            '"${habit.name}": $error');
      }
    }
  }

  /// The next occurrence of [time] (today if still ahead, otherwise tomorrow)
  /// in the device timezone.
  tz.TZDateTime _nextOccurrence(tz.TZDateTime now, DateTime time) {
    final today = tz.TZDateTime.from(
      DateTime(now.year, now.month, now.day, time.hour, time.minute),
      tz.local,
    );
    return today.isAfter(now) ? today : today.add(const Duration(days: 1));
  }
}

/// A [ReminderScheduler] that does nothing — used in tests.
class NoOpReminderScheduler implements ReminderScheduler {
  const NoOpReminderScheduler();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> requestPermissions() async {}

  @override
  Future<void> syncHabits(List<Habit> habits, {required bool enabled}) async {}
}
