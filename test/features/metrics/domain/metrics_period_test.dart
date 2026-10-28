import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/metrics/domain/date_range.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';

void main() {
  // Thursday.
  final today = LocalDate(2026, 10, 15);

  LocalDate oct(int day) => LocalDate(2026, 10, day);

  /// The buckets are contiguous: each starts the day after the one before.
  void expectContiguous(List<DateRange> buckets) {
    for (var i = 1; i < buckets.length; i++) {
      expect(buckets[i].first, buckets[i - 1].last.plusDays(1));
    }
  }

  group('AC3: week', () {
    test('is 7 one-day buckets ending today', () {
      expect(bucketsOf(MetricsPeriod.week, today), [
        for (var d = 9; d <= 15; d++) DateRange(oct(d), oct(d)),
      ]);
    });

    test('previous is the 7 days before', () {
      expect(previousBucketsOf(MetricsPeriod.week, today), [
        for (var d = 2; d <= 8; d++) DateRange(oct(d), oct(d)),
      ]);
    });
  });

  group('AC3: month', () {
    for (final (name, on) in [
      ('Thursday', today),
      ('Monday', oct(12)),
      ('Sunday', oct(18)),
    ]) {
      test('on a $name is 6 Monday–Sunday weeks ending this week', () {
        final buckets = bucketsOf(MetricsPeriod.month, on);
        expect(buckets, hasLength(6));
        expect(buckets.first.first, LocalDate(2026, 9, 7));
        expect(buckets.last.contains(on), isTrue);
        expect(buckets.last.last, oct(18));
        for (final bucket in buckets) {
          expect(bucket.first.weekday, DateTime.monday);
          expect(bucket.last.weekday, DateTime.sunday);
        }
        expectContiguous(buckets);
      });

      test('on a $name previous is the 6 weeks before, without gaps', () {
        final previous = previousBucketsOf(MetricsPeriod.month, on);
        expect(previous, hasLength(6));
        expect(previous.first.first, LocalDate(2026, 7, 27));
        expect(
          previous.last.last.plusDays(1),
          bucketsOf(MetricsPeriod.month, on).first.first,
        );
        expectContiguous(previous);
      });
    }
  });

  group('AC3: year', () {
    test('is 12 months ending with the current month', () {
      final buckets = bucketsOf(MetricsPeriod.year, today);
      expect(buckets, [
        for (var i = 0; i < 12; i++)
          DateRange(
            YearMonth(2025, 11).plusMonths(i).firstDay,
            YearMonth(2025, 11).plusMonths(i).lastDay,
          ),
      ]);
      expect(buckets.last, DateRange(oct(1), oct(31)));
    });

    test('previous is the 12 months before', () {
      final previous = previousBucketsOf(MetricsPeriod.year, today);
      expect(previous.first.first, LocalDate(2024, 11, 1));
      expect(previous.last.last, LocalDate(2025, 10, 31));
      expectContiguous(previous);
    });

    test('crosses the year in January', () {
      final buckets = bucketsOf(MetricsPeriod.year, LocalDate(2027, 1, 10));
      expect(buckets.first.first, LocalDate(2026, 2, 1));
      expect(
        buckets.last,
        DateRange(LocalDate(2027, 1, 1), LocalDate(2027, 1, 31)),
      );
      expectContiguous(buckets);
    });
  });

  test('spanOf runs from the first to the last bucket', () {
    expect(
      spanOf(bucketsOf(MetricsPeriod.month, today)),
      DateRange(LocalDate(2026, 9, 7), oct(18)),
    );
  });
}
