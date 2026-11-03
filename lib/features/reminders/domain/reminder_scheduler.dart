import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_reconciliation.dart';

/// The OS side of reminders: one-shot local notifications.
abstract interface class ReminderScheduler {
  /// Notifications scheduled and not yet shown.
  Future<List<ScheduledReminderRef>> pending();

  /// Notifications currently in the tray.
  Future<List<ScheduledReminderRef>> shown();

  /// Schedules [reminder] under [id], replacing any notification with that
  /// id.
  Future<void> schedule(PlannedReminder reminder, int id);

  /// Cancels a pending notification or removes a shown one.
  Future<void> cancel(int id);
}
