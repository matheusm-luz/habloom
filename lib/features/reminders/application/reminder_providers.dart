import 'package:habloom/features/reminders/data/local_notifications_scheduler.dart';
import 'package:habloom/features/reminders/data/platform_notification_access.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';
import 'package:habloom/features/reminders/domain/reminder_scheduler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_providers.g.dart';

/// The plugin-backed scheduler, with the platform calls beyond
/// [ReminderScheduler] (initialisation, launch details, time zone).
@Riverpod(keepAlive: true)
LocalNotificationsScheduler localNotificationsScheduler(Ref ref) =>
    LocalNotificationsScheduler();

/// The OS notifications. Tests override it with a `FakeReminderScheduler`.
@Riverpod(keepAlive: true)
ReminderScheduler reminderScheduler(Ref ref) =>
    ref.watch(localNotificationsSchedulerProvider);

/// Sets `tz.local` to the device's time zone and returns whether it
/// changed. Tests override it to count the calls.
@Riverpod(keepAlive: true)
Future<bool> Function() timeZoneRefresher(Ref ref) =>
    ref.watch(localNotificationsSchedulerProvider).refreshLocalTimeZone;

/// Done once `tz.local` follows the device, so reminders are never planned
/// in the default UTC zone. A failure keeps the current zone.
@Riverpod(keepAlive: true)
Future<void> localTimeZone(Ref ref) async {
  try {
    await ref.read(timeZoneRefresherProvider)();
  } on Exception {
    // Planning still works in the current zone; resume tries again.
  }
}

/// The notification permission. Tests override it with a
/// `FakeNotificationAccessGateway`.
@Riverpod(keepAlive: true)
NotificationAccessGateway notificationAccessGateway(Ref ref) =>
    PlatformNotificationAccess();
