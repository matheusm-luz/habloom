import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_ids.dart';
import 'package:meta/meta.dart';

/// A notification the OS holds (pending or shown): its id and the payload it
/// was scheduled with, or `null` when the payload is missing or malformed.
@immutable
final class ScheduledReminderRef {
  const new({required this.id, required this.payload});

  final int id;
  final ReminderPayload? payload;

  @override
  bool operator ==(Object other) =>
      other is ScheduledReminderRef &&
      other.id == id &&
      other.payload == payload;

  @override
  int get hashCode => Object.hash(id, payload);

  @override
  String toString() => 'ScheduledReminderRef($id, $payload)';
}

/// What to change in the OS so it holds the desired reminders. Cancel
/// [toCancel] first, then schedule [toSchedule]: a cancelled id may be
/// reused.
@immutable
final class ReminderPlanDiff {
  const new({required this.toCancel, required this.toSchedule});

  final List<int> toCancel;
  final List<IdentifiedReminder> toSchedule;

  bool get isEmpty => toCancel.isEmpty && toSchedule.isEmpty;
}

/// Diffs the [desired] reminders (from `planReminders`) against what the OS
/// holds. Notifications are matched by payload (habit id and date), never by
/// id.
///
/// - A [pending] notification stays when a desired reminder has its habit,
///   date and fingerprint; otherwise (not desired, changed, malformed
///   payload, duplicate) it is cancelled.
/// - A [shown] notification stays in the tray unless its payload is
///   malformed, its date is now checked in [completedDates], or its habit is
///   archived, absent from [habits] (deleted) or has no reminder.
/// - Desired reminders that are neither pending nor shown are scheduled,
///   under ids that do not clash with the ones that stay.
ReminderPlanDiff reconcileReminders({
  required List<PlannedReminder> desired,
  required List<ScheduledReminderRef> pending,
  required List<ScheduledReminderRef> shown,
  required Iterable<Habit> habits,
  required Map<String, Set<LocalDate>> completedDates,
  StringHash hash = fnv1a32,
}) {
  final habitsById = {for (final habit in habits) habit.id: habit};
  final desiredByKey = {
    for (final reminder in desired) (reminder.habitId, reminder.date): reminder,
  };
  final toCancel = <int>{};
  final keptIds = <int>{};
  final coveredKeys = <(String, LocalDate)>{};

  for (final ref in shown) {
    final payload = ref.payload;
    final habit = payload == null ? null : habitsById[payload.habitId];
    final keep =
        payload != null &&
        habit != null &&
        !habit.isArchived &&
        habit.reminderTime != null &&
        !(completedDates[payload.habitId]?.contains(payload.date) ?? false);
    if (keep) {
      keptIds.add(ref.id);
      coveredKeys.add((payload.habitId, payload.date));
    } else {
      toCancel.add(ref.id);
    }
  }

  for (final ref in pending) {
    if (keptIds.contains(ref.id)) continue;
    final payload = ref.payload;
    final key = payload == null ? null : (payload.habitId, payload.date);
    final wanted = desiredByKey[key];
    final keep =
        payload != null &&
        wanted != null &&
        wanted.fingerprint == payload.fingerprint &&
        coveredKeys.add(key!);
    if (keep) {
      keptIds.add(ref.id);
    } else {
      toCancel.add(ref.id);
    }
  }
  toCancel.removeAll(keptIds);

  final missing = desired.where(
    (r) => !coveredKeys.contains((r.habitId, r.date)),
  );
  return ReminderPlanDiff(
    toCancel: toCancel.toList(),
    toSchedule: assignIds(missing, reserved: keptIds, hash: hash),
  );
}
