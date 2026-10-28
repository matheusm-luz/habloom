import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/metrics/domain/tracked_habit.dart';
import 'package:habloom/features/metrics/domain/weekday_insight.dart';

import '../../../helpers/metrics.dart';

void main() {
  // Thursday. The window is 20 Aug … 14 Oct.
  final today = LocalDate(2026, 10, 15);
  final window = [for (var i = 56; i >= 1; i--) today.minusDays(i)];

  /// The dates of [weekday] in the window, oldest first.
  List<LocalDate> datesOf(int weekday) =>
      window.where((d) => d.weekday == weekday).toList();

  final fridays = datesOf(DateTime.friday);
  final mondays = datesOf(DateTime.monday);

  /// [dates] without the ones at [missed] (indices).
  Set<LocalDate> doneExcept(List<LocalDate> dates, Set<int> missed) => {
    for (var i = 0; i < dates.length; i++)
      if (!missed.contains(i)) dates[i],
  };

  WeekdayInsight? find(List<TrackedHabit> habits) =>
      findWeekdayInsight(habits: habits, today: today);

  test('thresholds are 8 weeks, 3 days and 50%', () {
    expect(InsightThresholds.lookbackWeeks, 8);
    expect(InsightThresholds.minCountedDays, 3);
    expect(InsightThresholds.minMissPercent, 50);
  });

  test('every weekday appears 8 times in the window', () {
    expect(window.first, LocalDate(2026, 8, 20));
    for (var weekday = 1; weekday <= 7; weekday++) {
      expect(datesOf(weekday), hasLength(8));
    }
    // Nothing checked: Monday wins the all-100% tie, with 8 of 8.
    expect(
      find([trackedDaily('a')]),
      const WeekdayInsight(habitId: 'a', weekday: 1, counted: 8, missed: 8),
    );
  });

  test('ignores a miss today and a miss 57 days ago', () {
    final done = {...window, today.minusDays(58)};
    expect(find([trackedDaily('a', completed: done)]), isNull);
  });

  group('AC6: qualifying', () {
    test('2 counted days never qualify', () {
      expect(
        find([
          trackedOn('a', {5}, start: today.minusDays(14)),
        ]),
        isNull,
      );
    });

    // Starts on 21 Sep: 3 counted Fridays (25 Sep, 2 and 9 Oct).
    final last3 = fridays.sublist(5);

    test('3 counted, 1 missed (33%) does not qualify', () {
      final habit = trackedOn(
        'a',
        {5},
        start: LocalDate(2026, 9, 21),
        completed: doneExcept(last3, {0}),
      );
      expect(find([habit]), isNull);
    });

    test('3 counted, 2 missed (67%) qualifies', () {
      final habit = trackedOn(
        'a',
        {5},
        start: LocalDate(2026, 9, 21),
        completed: doneExcept(last3, {0, 1}),
      );
      expect(
        find([habit]),
        const WeekdayInsight(habitId: 'a', weekday: 5, counted: 3, missed: 2),
      );
    });

    test('exactly 50% qualifies', () {
      final habit = trackedOn('a', {
        5,
      }, completed: doneExcept(fridays, {0, 2, 4, 6}));
      expect(find([habit])?.missed, 4);
    });

    test('none qualifying gives no insight', () {
      final habit = trackedOn('a', {
        5,
      }, completed: doneExcept(fridays, {0, 2, 4}));
      expect(find([habit]), isNull);
    });
  });

  group('AC6: ranking', () {
    test('the highest miss rate wins', () {
      final insight = find([
        trackedOn('a', {5}, completed: doneExcept(fridays, {0, 1, 2, 3})),
        trackedOn('b', {1}, completed: doneExcept(mondays, {0, 1, 2, 3, 4, 5})),
      ]);
      expect((insight?.habitId, insight?.weekday), ('b', 1));
    });

    test('a tie on rate goes to more misses', () {
      final insight = find([
        // 2 of 3.
        trackedOn(
          'a',
          {5},
          start: LocalDate(2026, 9, 21),
          completed: doneExcept(fridays.sublist(5), {0, 1}),
        ),
        // 4 of 6 (from 4 Sep).
        trackedOn(
          'b',
          {5},
          start: LocalDate(2026, 9, 1),
          completed: doneExcept(fridays.sublist(2), {0, 1, 2, 3}),
        ),
      ]);
      expect(
        insight,
        const WeekdayInsight(habitId: 'b', weekday: 5, counted: 6, missed: 4),
      );
    });

    test('then the earlier habit in the input order', () {
      final missed = doneExcept(fridays, {0, 1, 2, 3});
      final insight = find([
        trackedOn('a', {5}, completed: missed),
        trackedOn('b', {5}, completed: missed),
      ]);
      expect(insight?.habitId, 'a');
    });

    test('then the earlier weekday', () {
      final insight = find([
        trackedOn(
          'a',
          {1, 5},
          completed: {
            ...doneExcept(fridays, {0, 1, 2, 3}),
            ...doneExcept(mondays, {4, 5, 6, 7}),
          },
        ),
      ]);
      expect(insight?.weekday, DateTime.monday);
    });
  });
}
