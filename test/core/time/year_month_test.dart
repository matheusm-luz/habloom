import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/year_month.dart';

void main() {
  group('YearMonth construction', () {
    test('rejects a month outside 1..12', () {
      expect(() => YearMonth(2026, 13), throwsArgumentError);
      expect(() => YearMonth(2026, 0), throwsArgumentError);
    });

    test('of takes the month of a date', () {
      expect(YearMonth.of(LocalDate(2026, 10, 15)), YearMonth(2026, 10));
    });
  });

  group('first and last day', () {
    for (final (month, days) in [
      (YearMonth(2026, 10), 31),
      (YearMonth(2027, 2), 28),
      (YearMonth(2028, 2), 29),
      (YearMonth(2026, 4), 30),
    ]) {
      test('$month has $days days', () {
        expect(month.daysInMonth, days);
        expect(month.firstDay, LocalDate(month.year, month.month, 1));
        expect(month.lastDay, LocalDate(month.year, month.month, days));
      });
    }
  });

  group('plusMonths', () {
    for (final (from, months, to) in [
      (YearMonth(2026, 12), 1, YearMonth(2027, 1)),
      (YearMonth(2027, 1), -1, YearMonth(2026, 12)),
      (YearMonth(2026, 10), -13, YearMonth(2025, 9)),
      (YearMonth(2026, 10), 0, YearMonth(2026, 10)),
    ]) {
      test('$from + $months = $to', () {
        expect(from.plusMonths(months), to);
      });
    }
  });

  test('contains the first and last day only', () {
    final month = YearMonth(2026, 10);
    expect(month.contains(LocalDate(2026, 10, 1)), isTrue);
    expect(month.contains(LocalDate(2026, 10, 31)), isTrue);
    expect(month.contains(LocalDate(2026, 9, 30)), isFalse);
    expect(month.contains(LocalDate(2026, 11, 1)), isFalse);
  });

  test('ordering across a year boundary', () {
    final december = YearMonth(2026, 12);
    final january = YearMonth(2027, 1);
    expect(december.isBefore(january), isTrue);
    expect(january.isAfter(december), isTrue);
    expect(january.isBefore(december), isFalse);
    expect(december.isAfter(january), isFalse);
    expect(december.compareTo(january), lessThan(0));
    expect(january.compareTo(december), greaterThan(0));
    expect(december.compareTo(YearMonth(2026, 12)), 0);
  });

  test('equality is by value', () {
    expect(YearMonth(2026, 10), YearMonth(2026, 10));
    expect(YearMonth(2026, 10).hashCode, YearMonth(2026, 10).hashCode);
    expect(YearMonth(2026, 10), isNot(YearMonth(2026, 11)));
    expect(YearMonth(2026, 10), isNot(YearMonth(2025, 10)));
  });

  test('toString is yyyy-MM', () {
    expect(YearMonth(2026, 10).toString(), '2026-10');
    expect(YearMonth(2027, 1).toString(), '2027-01');
  });
}
