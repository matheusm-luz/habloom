import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';

/// Which dates a habit's check-ins may be created or removed on.
abstract final class CheckInWindow {
  /// How many days before today may still be edited.
  static const int days = 7;

  /// Whether [date] may be edited for [habit] on [today]: between
  /// today − [days] and today, and a scheduled day of the habit (which also
  /// rules out dates before its start date).
  static bool canEdit({
    required Habit habit,
    required LocalDate date,
    required LocalDate today,
  }) =>
      !date.isAfter(today) &&
      !date.isBefore(today.minusDays(days)) &&
      habit.isScheduledOn(date);
}

/// Thrown when a check-in is edited outside [CheckInWindow].
final class CheckInNotEditableException implements Exception {
  const new(this.habitId, this.date);

  final String habitId;
  final LocalDate date;

  @override
  String toString() =>
      'CheckInNotEditableException: $date is not editable for $habitId';
}
