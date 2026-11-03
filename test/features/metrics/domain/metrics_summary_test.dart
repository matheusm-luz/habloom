import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/metrics/domain/completion_tally.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:habloom/features/metrics/domain/metrics_summary.dart';
import 'package:habloom/features/metrics/domain/tracked_habit.dart';

import '../../../helpers/metrics.dart';

void main() {
  // Thursday. Semana = 9–15 Oct; the previous week = 2–8 Oct.
  final today = LocalDate(2026, 10, 15);

  LocalDate oct(int day) => LocalDate(2026, 10, day);

  var nextId = 0;

  /// [done] + [missed] habits that each count only on [date].
  List<TrackedHabit> on(LocalDate date, {int done = 0, int missed = 0}) => [
    for (var i = 0; i < done + missed; i++)
      TrackedHabit(
        id: 'h${nextId++}',
        countsOn: (d) => d == date,
        completedDates: i < done ? {date} : const {},
      ),
  ];

  MetricsSummary week(List<TrackedHabit> habits) => MetricsSummary.compute(
    habits: habits,
    period: MetricsPeriod.week,
    today: today,
  );

  test('has one point per bucket, in order', () {
    for (final period in MetricsPeriod.values) {
      final summary = MetricsSummary.compute(
        habits: [trackedDaily('a')],
        period: period,
        today: today,
      );
      expect(summary.points.map((p) => p.bucket), bucketsOf(period, today));
    }
  });

  test('AC2: the rate is pooled, not an average of the points', () {
    final summary = week([
      ...on(oct(9), done: 1),
      ...on(oct(10), done: 1, missed: 3),
    ]);
    expect(summary.points[0].percent, 100);
    expect(summary.points[1].percent, 25);
    expect(summary.tally, const CompletionTally(done: 2, counted: 5));
    expect(summary.percent, 40);
  });

  test('AC3: buckets with no counted habit-day have no point', () {
    // Starts on 12 Oct (Monday); scheduled on Mondays and Wednesdays.
    final summary = week([
      trackedOn('a', {1, 3}, start: oct(12), completed: {oct(12)}),
    ]);
    expect(summary.points.map((p) => p.percent), [
      null, // 9, before the start
      null, // 10
      null, // 11
      100, // 12
      null, // 13, not scheduled
      0, // 14
      null, // 15, not scheduled
    ]);
  });

  group('AC4: trend', () {
    final cases = <(String, List<TrackedHabit> Function(), int?)>[
      (
        '80 vs 74 → +6',
        () => [
          ...on(oct(10), done: 4, missed: 1),
          ...on(oct(3), done: 20, missed: 7),
        ],
        6,
      ),
      (
        '70 vs 73 → −3',
        () => [
          ...on(oct(10), done: 7, missed: 3),
          ...on(oct(3), done: 8, missed: 3),
        ],
        -3,
      ),
      ('equal → 0', () => [...on(oct(10), done: 1), ...on(oct(3), done: 1)], 0),
      ('previous empty → null', () => on(oct(10), done: 1), null),
      ('current empty → null', () => on(oct(3), done: 1), null),
    ];
    for (final (name, habits, expected) in cases) {
      test(name, () => expect(week(habits()).trend, expected));
    }
  });

  test("AC4: check-ins count done habit-days, today's included", () {
    final summary = week([
      // Counts on 14 and 15 Oct; the 13 Oct check-in is ignored.
      TrackedHabit(
        id: 'a',
        countsOn: (d) => d == oct(14) || d == oct(15),
        completedDates: {oct(13), oct(14), oct(15)},
      ),
    ]);
    expect(summary.checkIns, 2);
    expect(summary.checkIns, summary.tally.done);
  });

  test('byHabit is each habit tally over the period', () {
    final summary = week([
      trackedDaily('a', completed: {oct(9), oct(10)}),
      trackedDaily('b', start: oct(14), completed: {oct(15)}),
    ]);
    expect(summary.byHabit, {
      // 9–14 counted, today unchecked.
      'a': const CompletionTally(done: 2, counted: 6),
      'b': const CompletionTally(done: 1, counted: 2),
    });
  });

  test('hasData is false with no counted habit-day', () {
    expect(week([trackedDaily('a', start: today)]).hasData, isFalse);
    expect(week(const []).hasData, isFalse);
    expect(week([trackedDaily('a')]).hasData, isTrue);
  });
}
