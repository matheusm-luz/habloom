import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/metrics/domain/completion_tally.dart';
import 'package:habloom/features/metrics/domain/date_range.dart';
import 'package:meta/meta.dart';

/// The per-habit input of the cross-habit metrics: which dates the habit
/// counts on and which of them have a live check-in.
@immutable
final class TrackedHabit {
  const new({
    required this.id,
    required this.countsOn,
    required this.completedDates,
  });

  final String id;

  /// Whether the habit counts on a date (scheduled, started, not archived).
  final bool Function(LocalDate date) countsOn;

  final Set<LocalDate> completedDates;

  /// The habit-day of [date] on [today]: counted when the habit counts on
  /// [date] and it is not after [today]; today is counted only when done.
  /// Check-ins on dates that are not counted are ignored.
  CompletionTally tallyOn(LocalDate date, LocalDate today) {
    if (date.isAfter(today) || !countsOn(date)) return CompletionTally.zero;
    final done = completedDates.contains(date);
    if (!done && date == today) return CompletionTally.zero;
    return CompletionTally(done: done ? 1 : 0, counted: 1);
  }

  /// The sum of [tallyOn] over [range].
  CompletionTally tallyIn(DateRange range, LocalDate today) {
    var tally = CompletionTally.zero;
    for (final date in range.dates) {
      tally += tallyOn(date, today);
    }
    return tally;
  }
}
