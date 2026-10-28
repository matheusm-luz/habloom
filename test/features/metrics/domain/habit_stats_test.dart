import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/metrics/domain/habit_stats.dart';

bool daily(LocalDate _) => true;

bool monWedFri(LocalDate date) => const {1, 3, 5}.contains(date.weekday);

void main() {
  // Thursday.
  final today = LocalDate(2026, 10, 15);

  /// The daily dates from [start] for [count] days.
  Set<LocalDate> days(LocalDate start, int count) => {
    for (var i = 0; i < count; i++) start.plusDays(i),
  };

  HabitStats compute({
    required LocalDate startDate,
    required Set<LocalDate> completed,
    bool Function(LocalDate) isScheduled = daily,
  }) => HabitStats.compute(
    startDate: startDate,
    isScheduled: isScheduled,
    completedDates: completed,
    today: today,
  );

  group('AC6: completion rate', () {
    final start10 = today.minusDays(10);
    final nineOfTen = days(start10, 10)..remove(start10.plusDays(4));

    final cases = <(String, LocalDate, Set<LocalDate>, int?)>[
      ('started today, unchecked: no counted day', today, {}, null),
      ('started today, checked', today, {today}, 100),
      ('9 of 10 past days', start10, nineOfTen, 90),
      ('today unchecked does not lower it', start10, days(start10, 10), 100),
      ('today checked raises it', start10, {...nineOfTen, today}, 91),
      (
        '2 of 3 rounds to 67',
        today.minusDays(3),
        days(today.minusDays(3), 2),
        67,
      ),
      ('1 of 3 rounds to 33', today.minusDays(3), {today.minusDays(3)}, 33),
      (
        '1 of 8 rounds half up to 13',
        today.minusDays(8),
        {today.minusDays(8)},
        13,
      ),
    ];

    for (final (description, startDate, completed, expected) in cases) {
      test(description, () {
        expect(
          compute(startDate: startDate, completed: completed).completionPercent,
          expected,
        );
      });
    }

    test('ignores non-scheduled, pre-start and future check-ins', () {
      // Mon 2026-10-05 … Wed 2026-10-14: Mon, Wed, Fri, Mon, Wed scheduled.
      final startDate = LocalDate(2026, 10, 5);
      final base = {LocalDate(2026, 10, 5), LocalDate(2026, 10, 7)};
      final noisy = {
        ...base,
        LocalDate(2026, 10, 6), // Tuesday, not scheduled.
        LocalDate(2026, 10, 2), // Friday before the start date.
        today.plusDays(1), // Tomorrow (Friday).
      };
      final clean = compute(
        startDate: startDate,
        completed: base,
        isScheduled: monWedFri,
      );
      final withNoise = compute(
        startDate: startDate,
        completed: noisy,
        isScheduled: monWedFri,
      );
      expect(clean.completionPercent, 40);
      expect(withNoise.completionPercent, clean.completionPercent);
      expect(withNoise.timesDone, clean.timesDone);
    });
  });

  group('AC7: times done and days since start', () {
    test('times done counts scheduled completed dates up to today', () {
      final startDate = LocalDate(2026, 10, 5);
      final stats = compute(
        startDate: startDate,
        isScheduled: monWedFri,
        completed: {
          LocalDate(2026, 10, 5),
          LocalDate(2026, 10, 9),
          LocalDate(2026, 10, 13), // Tuesday, not scheduled.
          LocalDate(2026, 10, 14),
          LocalDate(2026, 10, 16), // Tomorrow.
        },
      );
      expect(stats.timesDone, 3);
    });

    test('times done includes today when checked', () {
      expect(compute(startDate: today, completed: {today}).timesDone, 1);
    });

    test('days since start is 1 on the start date', () {
      expect(compute(startDate: today, completed: {}).daysSinceStart, 1);
    });

    test('days since start is inclusive', () {
      expect(
        compute(startDate: today.minusDays(127), completed: {}).daysSinceStart,
        128,
      );
    });

    test('a Mon/Wed/Fri habit counts every calendar day since start', () {
      final stats = compute(
        startDate: LocalDate(2026, 10, 5),
        isScheduled: monWedFri,
        completed: {},
      );
      expect(stats.daysSinceStart, 11);
      expect(stats.timesDone, 0);
      expect(stats.completionPercent, 0);
    });
  });
}
