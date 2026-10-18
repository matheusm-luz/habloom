import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:meta/meta.dart';

/// The habits on Today, split into its three lists.
@immutable
final class TodaySections {
  const new({
    required this.scheduled,
    required this.otherDays,
    required this.archived,
  });

  /// Splits [ordered] (non-deleted habits, in the user's order) for [today].
  /// Each list keeps the input order.
  factory from(List<Habit> ordered, LocalDate today) {
    final scheduled = <Habit>[];
    final otherDays = <Habit>[];
    final archived = <Habit>[];
    for (final habit in ordered) {
      if (habit.isArchived) {
        archived.add(habit);
      } else if (habit.isScheduledOn(today)) {
        scheduled.add(habit);
      } else {
        otherDays.add(habit);
      }
    }
    return TodaySections(
      scheduled: List.unmodifiable(scheduled),
      otherDays: List.unmodifiable(otherDays),
      archived: List.unmodifiable(archived),
    );
  }

  /// Active habits scheduled today: "Seus hábitos".
  final List<Habit> scheduled;

  /// Active habits not scheduled today (other weekday, or start date in the
  /// future): "Outros dias".
  final List<Habit> otherDays;

  /// Archived habits: "Arquivados".
  final List<Habit> archived;

  /// Whether there is at least one active (non-archived) habit.
  bool get hasActive => scheduled.isNotEmpty || otherDays.isNotEmpty;
}
