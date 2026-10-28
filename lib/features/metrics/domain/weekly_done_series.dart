import 'package:habloom/core/time/local_date.dart';
import 'package:meta/meta.dart';

/// How many scheduled days of one calendar week (Monday to Sunday) a habit
/// was done on.
@immutable
final class WeekDone {
  const new({
    required this.monday,
    required this.done,
    required this.scheduled,
    this.beforeStart = false,
  });

  /// The first day of the week.
  final LocalDate monday;

  /// The completed scheduled days of the week.
  final int done;

  /// The scheduled days of the week on or after the start date and up to
  /// today.
  final int scheduled;

  /// Whether the whole week is before the habit's start date.
  final bool beforeStart;

  /// Whether every counted scheduled day of the week is done. In the current
  /// week, today counts as soon as it is scheduled, so a pending today keeps
  /// the week from being complete.
  bool get complete => !beforeStart && scheduled > 0 && done == scheduled;

  @override
  bool operator ==(Object other) =>
      other is WeekDone &&
      other.monday == monday &&
      other.done == done &&
      other.scheduled == scheduled &&
      other.beforeStart == beforeStart;

  @override
  int get hashCode => Object.hash(monday, done, scheduled, beforeStart);

  @override
  String toString() =>
      'WeekDone($monday, done: $done, scheduled: $scheduled, '
      'beforeStart: $beforeStart)';
}

/// The last [weeks] calendar weeks of a habit, ending with the week of
/// [today].
///
/// Only scheduled days on or after [startDate] and up to [today] count;
/// check-ins on other dates are ignored.
List<WeekDone> weeklyDoneSeries({
  required LocalDate startDate,
  required bool Function(LocalDate date) isScheduled,
  required Set<LocalDate> completedDates,
  required LocalDate today,
  int weeks = 8,
}) {
  final first = today.mondayOfWeek.minusDays((weeks - 1) * 7);
  return List.unmodifiable([
    for (var w = 0; w < weeks; w++)
      _week(
        first.plusDays(w * 7),
        startDate: startDate,
        isScheduled: isScheduled,
        completedDates: completedDates,
        today: today,
      ),
  ]);
}

WeekDone _week(
  LocalDate monday, {
  required LocalDate startDate,
  required bool Function(LocalDate date) isScheduled,
  required Set<LocalDate> completedDates,
  required LocalDate today,
}) {
  if (monday.plusDays(6).isBefore(startDate)) {
    return WeekDone(monday: monday, done: 0, scheduled: 0, beforeStart: true);
  }
  var scheduled = 0;
  var done = 0;
  for (var i = 0; i < 7; i++) {
    final date = monday.plusDays(i);
    if (date.isBefore(startDate) || date.isAfter(today)) continue;
    if (!isScheduled(date)) continue;
    scheduled += 1;
    if (completedDates.contains(date)) done += 1;
  }
  return WeekDone(monday: monday, done: done, scheduled: scheduled);
}
