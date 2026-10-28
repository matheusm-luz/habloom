import 'package:habloom/core/time/local_date.dart';
import 'package:meta/meta.dart';

/// What a day of a habit's recent weeks grid shows.
enum DayCellState {
  /// A scheduled day with a check-in.
  done,

  /// A past scheduled day without a check-in.
  missed,

  /// Today, scheduled, without a check-in yet (never [missed]).
  pending,

  /// Not on the schedule, before the start date or in the future.
  notScheduled,
}

/// One date of the recent weeks grid.
@immutable
final class DayCell {
  const new({required this.date, required this.state, this.isToday = false});

  final LocalDate date;
  final DayCellState state;
  final bool isToday;

  @override
  bool operator ==(Object other) =>
      other is DayCell &&
      other.date == date &&
      other.state == state &&
      other.isToday == isToday;

  @override
  int get hashCode => Object.hash(date, state, isToday);

  @override
  String toString() => 'DayCell($date, ${state.name}, isToday: $isToday)';
}

/// The last [weeks] calendar weeks (Monday first) of a habit, ending with
/// the week of [today]: `weeks * 7` cells in row order.
///
/// Days for which [isScheduled] is false, days before [startDate] and days
/// after [today] are [DayCellState.notScheduled], whatever [completedDates]
/// holds.
List<DayCell> recentWeeksGrid({
  required LocalDate startDate,
  required bool Function(LocalDate date) isScheduled,
  required Set<LocalDate> completedDates,
  required LocalDate today,
  int weeks = 6,
}) {
  final first = today.mondayOfWeek.minusDays((weeks - 1) * 7);
  return List.unmodifiable([
    for (var i = 0; i < weeks * 7; i++)
      _cell(
        first.plusDays(i),
        startDate: startDate,
        isScheduled: isScheduled,
        completedDates: completedDates,
        today: today,
      ),
  ]);
}

DayCell _cell(
  LocalDate date, {
  required LocalDate startDate,
  required bool Function(LocalDate date) isScheduled,
  required Set<LocalDate> completedDates,
  required LocalDate today,
}) {
  final scheduled =
      !date.isBefore(startDate) && !date.isAfter(today) && isScheduled(date);
  final state = switch (scheduled) {
    false => DayCellState.notScheduled,
    true when completedDates.contains(date) => DayCellState.done,
    true when date == today => DayCellState.pending,
    true => DayCellState.missed,
  };
  return DayCell(date: date, state: state, isToday: date == today);
}
