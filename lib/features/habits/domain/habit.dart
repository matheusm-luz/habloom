import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

part 'habit.freezed.dart';

/// A habit the user wants to build.
///
/// Timestamps are UTC instants. [startDate] is the local date the habit was
/// created; days before it are never scheduled. [sortOrder] is the habit's
/// place in the single order shared by every non-deleted habit.
/// [reminderTime] is the local wall-clock time of the habit's reminder, or
/// `null` when it has none.
@freezed
abstract class Habit with _$Habit {
  const factory({
    required String id,
    required String name,
    required HabitIcon icon,
    required Schedule schedule,
    required LocalDate startDate,
    required int sortOrder,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? archivedAt,
    LocalTime? reminderTime,
  }) = _Habit;

  const new _();

  bool get isArchived => archivedAt != null;

  /// The local date the habit was archived on, or `null` if it is active.
  /// Converted with `toLocal()`, as `Clock.today()` does.
  LocalDate? get archivedOn => switch (archivedAt) {
    final instant? => LocalDate.fromDateTime(instant.toLocal()),
    null => null,
  };

  /// Whether the habit counts on [date] (Agenda progress): a scheduled day
  /// before the date it was archived on, if any.
  bool countsOn(LocalDate date) {
    final archived = archivedOn;
    return isScheduledOn(date) && (archived == null || date.isBefore(archived));
  }

  /// Whether the habit is expected on [date]: on or after [startDate] and on
  /// one of the schedule's weekdays. Archiving is not considered here.
  bool isScheduledOn(LocalDate date) =>
      !date.isBefore(startDate) && schedule.includes(date.weekday);
}
