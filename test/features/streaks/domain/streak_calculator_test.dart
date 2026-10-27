import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/streaks/domain/shield.dart';
import 'package:habloom/features/streaks/domain/streak_calculator.dart';

import '../../../helpers/streak_cases.dart';

StreakStatus computeCase(
  String tokens, {
  LocalDate? today,
  bool todayChecked = false,
}) {
  final c = streakCase(tokens, today: today, todayChecked: todayChecked);
  return StreakCalculator.compute(
    startDate: c.startDate,
    isScheduled: c.isScheduled,
    completedDates: c.completedDates,
    today: c.today,
  );
}

typedef Expected = ({int streak, bool atRisk, int? missesLeft});

void expectStatus(StreakStatus status, Expected expected) {
  expect(status.streak, expected.streak, reason: 'streak');
  expect(status.atRisk, expected.atRisk, reason: 'atRisk');
  expect(status.missesLeft, expected.missesLeft, reason: 'missesLeft');
}

void main() {
  group('AC7: shield 2', () {
    final cases = <(String, Expected)>[
      ('d d m', (streak: 2, atRisk: true, missesLeft: 1)),
      ('d d m m', (streak: 0, atRisk: false, missesLeft: null)),
      ('d m d', (streak: 2, atRisk: false, missesLeft: null)),
    ];
    for (final (tokens, expected) in cases) {
      test(tokens, () => expectStatus(computeCase(tokens), expected));
    }
  });

  group('AC10: today', () {
    test('today unchecked is not a miss', () {
      expectStatus(computeCase('d d'), (
        streak: 2,
        atRisk: false,
        missesLeft: null,
      ));
    });

    test('today checked adds 1', () {
      expectStatus(computeCase('d d', todayChecked: true), (
        streak: 3,
        atRisk: false,
        missesLeft: null,
      ));
    });

    test('a check-in today clears the risk', () {
      expectStatus(computeCase('d m', todayChecked: true), (
        streak: 2,
        atRisk: false,
        missesLeft: null,
      ));
    });
  });

  test('empty history: streak 0, best 0, no shield', () {
    final status = computeCase('');
    expect(status.streak, 0);
    expect(status.best, 0);
    expect(status.shieldLevel, isNull);
    expect(status.shieldSize, 0);
    expect(status.atRisk, isFalse);
    expect(status.missesLeft, isNull);
  });

  test('misses before any done day change nothing', () {
    expectStatus(computeCase('m m d'), (
      streak: 1,
      atRisk: false,
      missesLeft: null,
    ));
  });

  test('shield getters follow the streak', () {
    final status = computeCase('d d m');
    expect(status.shieldLevel, ShieldLevel.sprouting);
    expect(status.shieldSize, 2);
    expect(status.missesInRow, 1);
  });

  group('AC8: shield boundaries', () {
    final cases = <(String, Expected)>[
      ('d×20 m m', (streak: 0, atRisk: false, missesLeft: null)),
      ('d×21 m m', (streak: 21, atRisk: true, missesLeft: 1)),
      ('d×21 m m m', (streak: 0, atRisk: false, missesLeft: null)),
      ('d×65 m m m', (streak: 0, atRisk: false, missesLeft: null)),
      ('d×66 m m m', (streak: 66, atRisk: true, missesLeft: 1)),
      ('d×66 m m m m', (streak: 0, atRisk: false, missesLeft: null)),
      ('d×66 m', (streak: 66, atRisk: true, missesLeft: 3)),
    ];
    for (final (tokens, expected) in cases) {
      test(tokens, () => expectStatus(computeCase(tokens), expected));
    }
  });

  group('AC11: best streak', () {
    test('d×5 m m d d -> streak 2, best 5', () {
      final status = computeCase('d×5 m m d d');
      expect(status.streak, 2);
      expect(status.best, 5);
    });

    test('d×3 m d×4 -> streak 7, best 7', () {
      final status = computeCase('d×3 m d×4');
      expect(status.streak, 7);
      expect(status.best, 7);
    });

    test('best is never below the streak or any earlier streak', () {
      final random = Random(42);
      for (var run = 0; run < 200; run++) {
        final length = 1 + random.nextInt(90);
        final tokens = [
          for (var i = 0; i < length; i++)
            if (random.nextInt(3) == 0) 'm' else 'd',
        ];
        var highest = 0;
        for (var end = 1; end <= length; end++) {
          final status = computeCase(tokens.take(end).join(' '));
          expect(status.best, greaterThanOrEqualTo(status.streak));
          highest = max(highest, status.streak);
          expect(
            status.best,
            greaterThanOrEqualTo(highest),
            reason: tokens.take(end).join(' '),
          );
        }
      }
    });
  });

  test('AC19: misses while archived reset the streak, best is kept', () {
    final status = computeCase('d×5 m m');
    expect(status.streak, 0);
    expect(status.best, 5);
  });

  group('AC9: scheduled days, start date, future check-ins', () {
    // Thursday 2026-10-15; Monday 10-05 to Wednesday 10-14 below.
    final today = LocalDate(2026, 10, 15);
    final monday = LocalDate(2026, 10, 5);
    bool monWedFri(LocalDate date) => const {1, 3, 5}.contains(date.weekday);
    final monWedFriDone = {
      for (final day in const [5, 7, 9, 12, 14]) LocalDate(2026, 10, day),
    };

    StreakStatus compute(
      Set<LocalDate> done, {
      LocalDate? startDate,
      bool Function(LocalDate)? isScheduled,
      LocalDate? on,
    }) => StreakCalculator.compute(
      startDate: startDate ?? monday,
      isScheduled: isScheduled ?? monWedFri,
      completedDates: done,
      today: on ?? today,
    );

    test('unscheduled days without check-ins are not misses', () {
      final status = compute(monWedFriDone);
      expect(status.streak, 5);
      expect(status.atRisk, isFalse);
    });

    test('a check-in on an unscheduled day adds nothing', () {
      final status = compute({...monWedFriDone, LocalDate(2026, 10, 13)});
      expect(status.streak, 5);
      expect(status.best, 5);
    });

    test('check-ins before the start date are ignored', () {
      final status = compute(monWedFriDone, startDate: LocalDate(2026, 10, 12));
      expect(status.streak, 2);
      expect(status.best, 2);
    });

    test('a check-in dated after today counts only once it is reached', () {
      bool daily(LocalDate _) => true;
      final done = {
        LocalDate(2026, 10, 13),
        LocalDate(2026, 10, 14),
        LocalDate(2026, 10, 16),
      };
      final start = LocalDate(2026, 10, 13);

      final beforeIt = compute(done, startDate: start, isScheduled: daily);
      expect(beforeIt.streak, 2);
      expect(beforeIt.atRisk, isFalse);

      final onIt = compute(
        done,
        startDate: start,
        isScheduled: daily,
        on: today.plusDays(1),
      );
      expect(onIt.streak, 3);
      expect(onIt.atRisk, isFalse);
    });
  });

  test('AC12: the schedule applies to the whole history', () {
    final done = {
      for (final day in const [5, 7, 9, 12, 14]) LocalDate(2026, 10, day),
    };
    StreakStatus withSchedule(bool Function(LocalDate) isScheduled) =>
        StreakCalculator.compute(
          startDate: LocalDate(2026, 10, 5),
          isScheduled: isScheduled,
          completedDates: done,
          today: LocalDate(2026, 10, 15),
        );

    final daily = withSchedule((_) => true);
    expect(daily.streak, 2);
    expect(daily.best, 3);

    final monWedFri = withSchedule(
      (date) => const {1, 3, 5}.contains(date.weekday),
    );
    expect(monWedFri.streak, 5);
    expect(monWedFri.best, 5);
  });

  group('date boundaries', () {
    test('across 2026-02-28 -> 2026-03-01', () {
      final today = LocalDate(2026, 3, 2);
      expect(computeCase('d d d', today: today).streak, 3);
      expectStatus(computeCase('d d m', today: today), (
        streak: 2,
        atRisk: true,
        missesLeft: 1,
      ));
    });

    for (final today in [LocalDate(2026, 3, 10), LocalDate(2026, 10, 27)]) {
      test('across a DST change, today $today', () {
        expect(computeCase('d×5', today: today).streak, 5);
        expect(computeCase('d×5', today: today, todayChecked: true).streak, 6);
      });
    }
  });
}
