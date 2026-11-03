import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/metrics/domain/completion_tally.dart';
import 'package:habloom/features/metrics/domain/date_range.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:habloom/features/metrics/domain/tracked_habit.dart';
import 'package:meta/meta.dart';

/// One chart point: the pooled tally of a bucket of the period.
@immutable
final class MetricsPoint {
  const new({required this.bucket, required this.tally});

  final DateRange bucket;
  final CompletionTally tally;

  /// The bucket's rate; `null` (a gap in the line) with no counted day.
  int? get percent => tally.percent;

  @override
  bool operator ==(Object other) =>
      other is MetricsPoint && other.bucket == bucket && other.tally == tally;

  @override
  int get hashCode => Object.hash(bucket, tally);

  @override
  String toString() => 'MetricsPoint($bucket, $tally)';
}

/// The cross-habit numbers of a period: chart points, the pooled rate, the
/// trend against the previous period, check-ins and per-habit tallies.
@immutable
final class MetricsSummary {
  const new({
    required this.period,
    required this.points,
    required this.tally,
    required this.previousPercent,
    required this.byHabit,
  });

  /// Computes the summary of [period] on [today] for [habits].
  factory compute({
    required List<TrackedHabit> habits,
    required MetricsPeriod period,
    required LocalDate today,
  }) {
    final byHabit = <String, CompletionTally>{
      for (final habit in habits) habit.id: CompletionTally.zero,
    };
    final points = <MetricsPoint>[];
    for (final bucket in bucketsOf(period, today)) {
      var tally = CompletionTally.zero;
      for (final habit in habits) {
        final habitTally = habit.tallyIn(bucket, today);
        tally += habitTally;
        byHabit[habit.id] = byHabit[habit.id]! + habitTally;
      }
      points.add(MetricsPoint(bucket: bucket, tally: tally));
    }

    final previousSpan = spanOf(previousBucketsOf(period, today));
    var previous = CompletionTally.zero;
    for (final habit in habits) {
      previous += habit.tallyIn(previousSpan, today);
    }

    return MetricsSummary(
      period: period,
      points: List.unmodifiable(points),
      tally: points.fold(CompletionTally.zero, (sum, p) => sum + p.tally),
      previousPercent: previous.percent,
      byHabit: Map.unmodifiable(byHabit),
    );
  }

  final MetricsPeriod period;

  /// One point per bucket of [period], oldest first.
  final List<MetricsPoint> points;

  /// The pooled tally of every habit-day of the period.
  final CompletionTally tally;

  /// The pooled rate of the previous period.
  final int? previousPercent;

  /// Each habit's tally over the period, keyed by habit id.
  final Map<String, CompletionTally> byHabit;

  /// The period's rate ("Média geral").
  int? get percent => tally.percent;

  /// [percent] minus [previousPercent] in points, from the rounded values so
  /// it matches the shown average; `null` when either is empty.
  int? get trend => switch ((percent, previousPercent)) {
    (final current?, final previous?) => current - previous,
    _ => null,
  };

  /// Done habit-days in the period, today's included.
  int get checkIns => tally.done;

  /// Whether the period has any counted habit-day.
  bool get hasData => tally.counted > 0;
}
