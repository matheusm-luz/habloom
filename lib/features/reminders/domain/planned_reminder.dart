import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/reminders/domain/reminder_ids.dart';
import 'package:meta/meta.dart';

/// Which body text a reminder notification shows.
enum ReminderBody {
  /// "Hora de cuidar do seu hábito."
  normal,

  /// The habit's streak is at risk on the reminder's date.
  atRisk,
}

/// What identifies a scheduled or shown reminder notification: the habit and
/// date it is for, and the [PlannedReminder.fingerprint] it was scheduled
/// with. Stored in the notification payload.
@immutable
final class ReminderPayload {
  const new({
    required this.habitId,
    required this.date,
    required this.fingerprint,
  });

  final String habitId;
  final LocalDate date;
  final String fingerprint;

  @override
  bool operator ==(Object other) =>
      other is ReminderPayload &&
      other.habitId == habitId &&
      other.date == date &&
      other.fingerprint == fingerprint;

  @override
  int get hashCode => Object.hash(habitId, date, fingerprint);

  @override
  String toString() => 'ReminderPayload($habitId, $date, $fingerprint)';
}

/// A one-shot notification the app wants for one habit on one date.
@immutable
final class PlannedReminder {
  const new({
    required this.habitId,
    required this.date,
    required this.time,
    required this.title,
    required this.body,
  });

  final String habitId;
  final LocalDate date;

  /// Local wall-clock time on [date].
  final LocalTime time;

  /// The habit name.
  final String title;
  final ReminderBody body;

  /// A stable digest of what the notification shows and when: changes when
  /// [time], [title] or [body] changes, so a scheduled notification with an
  /// older fingerprint is replaced.
  String get fingerprint =>
      fnv1a32('${time.toIsoString()}|${body.name}|$title')
          .toRadixString(16)
          .padLeft(8, '0');

  ReminderPayload get payload =>
      ReminderPayload(habitId: habitId, date: date, fingerprint: fingerprint);

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder &&
      other.habitId == habitId &&
      other.date == date &&
      other.time == time &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode => Object.hash(habitId, date, time, title, body);

  @override
  String toString() =>
      'PlannedReminder($habitId, $date $time, ${body.name}, "$title")';
}
