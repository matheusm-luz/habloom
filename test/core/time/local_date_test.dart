import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';

void main() {
  group('LocalDate construction', () {
    test('accepts valid dates', () {
      final date = LocalDate(2026, 10, 15);
      expect(date.year, 2026);
      expect(date.month, 10);
      expect(date.day, 15);
    });

    for (final (year, month, day) in [
      (2025, 2, 29),
      (2026, 13, 1),
      (2026, 0, 1),
      (2026, 4, 31),
      (2026, 1, 0),
      (2026, 1, 32),
    ]) {
      test('rejects $year-$month-$day', () {
        expect(() => LocalDate(year, month, day), throwsArgumentError);
      });
    }
  });

  group('leap years', () {
    for (final (year, isLeap) in [
      (1900, false),
      (2000, true),
      (2024, true),
      (2025, false),
      (2100, false),
    ]) {
      test('$year is ${isLeap ? '' : 'not '}a leap year', () {
        expect(LocalDate.isLeapYear(year), isLeap);
        if (isLeap) {
          expect(LocalDate(year, 2, 29).day, 29);
        } else {
          expect(() => LocalDate(year, 2, 29), throwsArgumentError);
        }
      });
    }
  });

  group('plusDays / minusDays', () {
    for (final (from, days, to) in [
      (LocalDate(2026, 1, 31), 1, LocalDate(2026, 2, 1)),
      (LocalDate(2025, 2, 28), 1, LocalDate(2025, 3, 1)),
      (LocalDate(2024, 2, 28), 1, LocalDate(2024, 2, 29)),
      (LocalDate(2024, 2, 29), 1, LocalDate(2024, 3, 1)),
      (LocalDate(2025, 12, 31), 1, LocalDate(2026, 1, 1)),
      (LocalDate(2026, 10, 15), 0, LocalDate(2026, 10, 15)),
      (LocalDate(2026, 10, 15), 365, LocalDate(2027, 10, 15)),
      (LocalDate(2026, 3, 28), 2, LocalDate(2026, 3, 30)),
      (LocalDate(2026, 10, 24), 2, LocalDate(2026, 10, 26)),
    ]) {
      test('$from + $days = $to', () {
        expect(from.plusDays(days), to);
        expect(to.minusDays(days), from);
      });
    }

    test('negative plusDays goes backwards', () {
      expect(LocalDate(2026, 1, 1).plusDays(-1), LocalDate(2025, 12, 31));
    });
  });

  group('daysUntil', () {
    test('counts days across years', () {
      expect(LocalDate(2025, 12, 31).daysUntil(LocalDate(2026, 1, 1)), 1);
      expect(LocalDate(2024, 1, 1).daysUntil(LocalDate(2025, 1, 1)), 366);
      expect(LocalDate(2025, 1, 1).daysUntil(LocalDate(2026, 1, 1)), 365);
    });

    test('is negative when the other date is earlier', () {
      expect(LocalDate(2026, 1, 1).daysUntil(LocalDate(2025, 12, 31)), -1);
    });

    test('is zero for the same date', () {
      expect(LocalDate(2026, 10, 15).daysUntil(LocalDate(2026, 10, 15)), 0);
    });
  });

  group('weekday', () {
    for (final (date, weekday) in [
      (LocalDate(2026, 10, 15), DateTime.thursday),
      (LocalDate(2024, 2, 29), DateTime.thursday),
      (LocalDate(2000, 1, 1), DateTime.saturday),
      (LocalDate(2026, 10, 18), DateTime.sunday),
      (LocalDate(2026, 10, 19), DateTime.monday),
    ]) {
      test('$date is ISO weekday $weekday', () {
        expect(date.weekday, weekday);
      });
    }
  });

  group('mondayOfWeek', () {
    for (var day = 12; day <= 18; day++) {
      final date = LocalDate(2026, 10, day);
      test('$date is in the week of 2026-10-12', () {
        expect(date.mondayOfWeek, LocalDate(2026, 10, 12));
      });
    }

    test('crosses a year boundary', () {
      expect(LocalDate(2027, 1, 1).mondayOfWeek, LocalDate(2026, 12, 28));
    });

    test('crosses a month boundary', () {
      expect(LocalDate(2026, 3, 1).mondayOfWeek, LocalDate(2026, 2, 23));
    });
  });

  group('parse / format', () {
    test('round-trips with zero padding', () {
      final date = LocalDate(2026, 1, 5);
      expect(date.toIsoString(), '2026-01-05');
      expect(date.toString(), '2026-01-05');
      expect(LocalDate.parse('2026-01-05'), date);
    });

    test('pads years below 1000', () {
      expect(LocalDate(999, 12, 31).toIsoString(), '0999-12-31');
    });

    for (final input in [
      '2026-1-05',
      '2026-01-5',
      '2026/01/05',
      '2026-02-30',
      '2026-13-01',
      '20260105',
      '2026-01-05T00:00:00',
      '',
    ]) {
      test('rejects "$input"', () {
        expect(LocalDate.tryParse(input), isNull);
        expect(() => LocalDate.parse(input), throwsFormatException);
      });
    }
  });

  group('comparison and equality', () {
    final a = LocalDate(2025, 12, 31);
    final b = LocalDate(2026, 1, 1);

    test('orders chronologically', () {
      expect(a.compareTo(b), lessThan(0));
      expect(b.compareTo(a), greaterThan(0));
      expect(a.compareTo(LocalDate(2025, 12, 31)), 0);
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a.isAfter(b), isFalse);
      expect(a.isBefore(a), isFalse);
      expect([b, a, LocalDate(2026, 1, 2)]..sort(), [
        a,
        b,
        LocalDate(2026, 1, 2),
      ]);
    });

    test('equal dates are equal and share a hashCode', () {
      expect(LocalDate(2026, 10, 15), LocalDate(2026, 10, 15));
      expect(
        LocalDate(2026, 10, 15).hashCode,
        LocalDate(2026, 10, 15).hashCode,
      );
      expect(LocalDate(2026, 10, 15), isNot(LocalDate(2026, 10, 16)));
    });
  });

  group('fromDateTime', () {
    test('ignores the time of day', () {
      expect(
        LocalDate.fromDateTime(DateTime(2026, 10, 15, 23, 59, 59, 999)),
        LocalDate(2026, 10, 15),
      );
      expect(
        LocalDate.fromDateTime(DateTime(2026, 10, 15)),
        LocalDate(2026, 10, 15),
      );
    });

    test('uses the calendar fields of the given DateTime', () {
      expect(
        LocalDate.fromDateTime(DateTime.utc(2026, 3, 29, 1, 30)),
        LocalDate(2026, 3, 29),
      );
    });

    test('is DST-safe across a whole year of local midnights', () {
      var expected = LocalDate(2026, 1, 1);
      for (var i = 0; i < 366; i++) {
        final local = DateTime(2026, 1, 1 + i);
        expect(LocalDate.fromDateTime(local), expected);
        expected = expected.plusDays(1);
      }
    });
  });
}
