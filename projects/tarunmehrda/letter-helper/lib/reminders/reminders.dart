import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/letter.dart';
import '../ui/format.dart';

abstract interface class Reminders {
  /// Sets the reminder of a saved letter, replacing an earlier one.
  ///
  /// Returns false when the user does not allow notifications.
  Future<bool> update(Letter letter);

  Future<void> cancel(Letter letter);
}

class PhoneReminders implements Reminders {
  PhoneReminders._(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static Future<PhoneReminders> open() async {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
    return PhoneReminders._(plugin);
  }

  @override
  Future<bool> update(Letter letter) async {
    await cancel(letter);
    final time = letter.reminderTime;
    if (letter.done || time == null || !time.isAfter(DateTime.now())) {
      return true;
    }
    final allowed = await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    if (allowed == false) return false;
    await _plugin.zonedSchedule(
      id: letter.id!,
      title: letter.title,
      body: reminderText(letter),
      // A fixed moment, so the time zone does not matter.
      scheduledDate: tz.TZDateTime.from(time, tz.UTC),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'due_dates',
          'Due dates',
          channelDescription: 'Reminders before a bill or letter is due',
          importance: Importance.high,
          priority: Priority.high,
          // The lock screen must not show what someone owes.
          visibility: NotificationVisibility.private,
        ),
      ),
      // May arrive up to an hour late, but needs no special permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
  }

  @override
  Future<void> cancel(Letter letter) => _plugin.cancel(id: letter.id!);
}
