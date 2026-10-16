import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/local_date.dart';

void main() {
  group('FixedClock', () {
    test('now returns the fixed instant', () {
      final instant = DateTime(2026, 10, 15, 9);
      expect(FixedClock(instant).now(), instant);
    });

    test('today returns the local calendar date', () {
      expect(
        FixedClock(DateTime(2026, 10, 15, 9)).today(),
        LocalDate(2026, 10, 15),
      );
    });

    test('today is correct just before and at midnight', () {
      expect(
        FixedClock(DateTime(2026, 10, 15, 23, 59, 59, 999)).today(),
        LocalDate(2026, 10, 15),
      );
      expect(
        FixedClock(DateTime(2026, 10, 16)).today(),
        LocalDate(2026, 10, 16),
      );
    });

    test('today uses the local calendar date of a UTC instant', () {
      final utc = DateTime.utc(2026, 10, 15, 12);
      expect(FixedClock(utc).today(), LocalDate.fromDateTime(utc.toLocal()));
    });
  });

  group('SystemClock', () {
    test('now returns the current local time', () {
      final before = DateTime.now();
      final now = const SystemClock().now();
      final after = DateTime.now();
      expect(now.isUtc, isFalse);
      expect(now.isBefore(before), isFalse);
      expect(now.isAfter(after), isFalse);
    });

    test('today is the current local date', () {
      final before = LocalDate.fromDateTime(DateTime.now());
      final today = const SystemClock().today();
      final after = LocalDate.fromDateTime(DateTime.now());
      expect(today == before || today == after, isTrue);
    });
  });
}
