import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/domain/day_part.dart';

void main() {
  DateTime at(int hour, int minute) => DateTime(2026, 10, 15, hour, minute);

  group('DayPart.at', () {
    final cases = <(DateTime, DayPart)>[
      (at(4, 59), DayPart.evening),
      (at(5, 0), DayPart.morning),
      (at(11, 59), DayPart.morning),
      (at(12, 0), DayPart.afternoon),
      (at(17, 59), DayPart.afternoon),
      (at(18, 0), DayPart.evening),
      (at(0, 0), DayPart.evening),
      (at(23, 59), DayPart.evening),
    ];
    for (final (time, part) in cases) {
      test('${time.hour}:${time.minute} is $part', () {
        expect(DayPart.at(time), part);
      });
    }
  });

  group('nextDayPartBoundary', () {
    final cases = <(DateTime, DateTime)>[
      (at(0, 0), at(5, 0)),
      (at(4, 59), at(5, 0)),
      (at(5, 0), at(12, 0)),
      (at(11, 59), at(12, 0)),
      (at(12, 0), at(18, 0)),
      (at(17, 59), at(18, 0)),
      (at(18, 0), DateTime(2026, 10, 16)),
      (at(23, 59), DateTime(2026, 10, 16)),
      (DateTime(2026, 10, 31, 20), DateTime(2026, 11)),
      (DateTime(2026, 12, 31, 23, 59), DateTime(2027)),
    ];
    for (final (now, next) in cases) {
      test('from $now is $next', () {
        expect(nextDayPartBoundary(now), next);
      });
    }
  });
}
