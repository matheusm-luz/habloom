import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';

/// Which dates a habit's check-ins may be created or removed on.
abstract final class CheckInWindow {
  /// How many days before today may still be edited.
  static const int days = 7;

  /// Whether [date] may be edited for [habit] on [today]: the habit is not
  /// archived, [date] is between today − [days] and today, and it is a
  /// scheduled day of the habit (which also rules out dates before its start
  /// date).
  static bool canEdit({
    required Habit habit,
    required LocalDate date,
    required LocalDate today,
  }) =>
      !habit.isArchived &&
      !date.isAfter(today) &&
      !date.isBefore(today.minusDays(days)) &&
      habit.isScheduledOn(date);

  /// The dates in today − [days] … today that [canEdit] allows for [habit].
  static Set<LocalDate> editableDates({
    required Habit habit,
    required LocalDate today,
  }) => {
    for (var i = 0; i <= days; i++)
      if (canEdit(habit: habit, date: today.minusDays(i), today: today))
        today.minusDays(i),
  };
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
