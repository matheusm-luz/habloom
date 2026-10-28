import 'package:habloom/core/time/local_date.dart';
import 'package:meta/meta.dart';

/// A habit's headline numbers, derived from its check-ins.
@immutable
final class HabitStats {
  const new({
    required this.completionPercent,
    required this.timesDone,
    required this.daysSinceStart,
  });

  /// Computes the stats on [today] from the completed dates.
  ///
  /// The counted days are the scheduled days from [startDate] through the
  /// day before [today], plus [today] when it is completed. Days for which
  /// [isScheduled] is false, days before [startDate] and dates after [today]
  /// in [completedDates] are ignored, as in the streak engine.
  factory compute({
    required LocalDate startDate,
    required bool Function(LocalDate date) isScheduled,
    required Set<LocalDate> completedDates,
    required LocalDate today,
  }) {
    var counted = 0;
    var done = 0;
    for (var date = startDate; !date.isAfter(today); date = date.plusDays(1)) {
      if (!isScheduled(date)) continue;
      final completed = completedDates.contains(date);
      if (completed) done += 1;
      if (completed || date != today) counted += 1;
    }
    return HabitStats(
      completionPercent: counted == 0 ? null : (done * 100 / counted).round(),
      timesDone: done,
      daysSinceStart: startDate.daysUntil(today) + 1,
    );
  }

  /// Completed counted days / counted days, rounded to a whole percent, or
  /// `null` when no day is counted yet.
  final int? completionPercent;

  /// The number of completed scheduled days up to today.
  final int timesDone;

  /// Calendar days from the start date to today, inclusive.
  final int daysSinceStart;

  @override
  bool operator ==(Object other) =>
      other is HabitStats &&
      other.completionPercent == completionPercent &&
      other.timesDone == timesDone &&
      other.daysSinceStart == daysSinceStart;

  @override
  int get hashCode => Object.hash(completionPercent, timesDone, daysSinceStart);

  @override
  String toString() =>
      'HabitStats(completionPercent: $completionPercent, '
      'timesDone: $timesDone, daysSinceStart: $daysSinceStart)';
}
