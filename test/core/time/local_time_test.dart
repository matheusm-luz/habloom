// These tests build 08:00 by hand on purpose, to check it.
// ignore_for_file: use_named_constants

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_time.dart';

void main() {
  group('LocalTime construction', () {
    test('accepts valid times', () {
      const time = LocalTime(8, 0);
      expect(time.hour, 8);
      expect(time.minute, 0);
      expect(const LocalTime(0, 0).minuteOfDay, 0);
      expect(const LocalTime(23, 59).minuteOfDay, 1439);
    });

    for (final (hour, minute) in [(-1, 0), (24, 0), (0, -1), (0, 60)]) {
      test('rejects $hour:$minute', () {
        expect(() => LocalTime(hour, minute), throwsA(isA<AssertionError>()));
      });
    }
  });

  group('parse', () {
    test('reads HH:mm', () {
      expect(LocalTime.parse('07:30'), const LocalTime(7, 30));
      expect(LocalTime.tryParse('23:59'), const LocalTime(23, 59));
    });

    for (final input in ['7:30', '24:00', '07:60', '0730', '', ' 07:30']) {
      test('rejects "$input"', () {
        expect(() => LocalTime.parse(input), throwsFormatException);
        expect(LocalTime.tryParse(input), isNull);
      });
    }
  });

  group('toIsoString', () {
    test('zero-pads hour and minute', () {
      expect(const LocalTime(8, 5).toIsoString(), '08:05');
      expect(const LocalTime(8, 5).toString(), '08:05');
    });

    for (final time in const [LocalTime(0, 0), LocalTime(23, 59)]) {
      test('round-trips $time', () {
        expect(LocalTime.parse(time.toIsoString()), time);
      });
    }
  });

  test('minuteOfDay counts minutes since midnight', () {
    expect(const LocalTime(7, 30).minuteOfDay, 450);
  });

  test('compareTo orders by minute of day', () {
    final times = [
      const LocalTime(21, 0),
      const LocalTime(7, 30),
      const LocalTime(7, 5),
      const LocalTime(0, 0),
    ]..sort();
    expect(times, const [
      LocalTime(0, 0),
      LocalTime(7, 5),
      LocalTime(7, 30),
      LocalTime(21, 0),
    ]);
    expect(const LocalTime(8, 0).compareTo(const LocalTime(8, 0)), 0);
  });

  test('fromDateTime keeps hour and minute and drops seconds', () {
    expect(
      LocalTime.fromDateTime(DateTime(2026, 11, 3, 9, 41, 59, 999)),
      const LocalTime(9, 41),
    );
  });

  test('defaultReminder is 08:00', () {
    expect(LocalTime.defaultReminder, const LocalTime(8, 0));
  });

  test('equality and hashCode follow hour and minute', () {
    expect(const LocalTime(7, 30), LocalTime.parse('07:30'));
    expect(const LocalTime(7, 30).hashCode, LocalTime.parse('07:30').hashCode);
    expect(const LocalTime(7, 30), isNot(const LocalTime(7, 31)));
  });
}
