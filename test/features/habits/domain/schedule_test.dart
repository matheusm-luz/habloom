import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

void main() {
  const allDays = {1, 2, 3, 4, 5, 6, 7};

  group('Schedule.fromWeekdays', () {
    test('throws on an empty set', () {
      expect(() => Schedule.fromWeekdays(const {}), throwsArgumentError);
    });

    test('gives a DailySchedule for all 7 days', () {
      expect(Schedule.fromWeekdays(allDays), isA<DailySchedule>());
    });

    test('gives a WeekdaysSchedule for 1 to 6 days', () {
      for (var count = 1; count <= 6; count++) {
        final days = allDays.take(count).toSet();
        expect(
          Schedule.fromWeekdays(days),
          isA<WeekdaysSchedule>(),
          reason: '$days',
        );
      }
    });

    test('throws on an out-of-range weekday', () {
      expect(() => Schedule.fromWeekdays(const {0}), throwsArgumentError);
      expect(() => Schedule.fromWeekdays(const {1, 8}), throwsArgumentError);
    });
  });

  group('includes', () {
    test('daily includes every ISO weekday', () {
      const schedule = DailySchedule();
      for (final day in allDays) {
        expect(schedule.includes(day), isTrue);
      }
    });

    test('weekdays includes only its days', () {
      final schedule = Schedule.fromWeekdays(const {
        DateTime.monday,
        DateTime.wednesday,
        DateTime.friday,
      });
      expect(
        [for (final day in allDays) schedule.includes(day)],
        [true, false, true, false, true, false, false],
      );
    });
  });

  test('weekdays are sorted Monday first', () {
    expect(Schedule.fromWeekdays(const {7, 3, 1}).weekdays, [1, 3, 7]);
    expect(const DailySchedule().weekdays, [1, 2, 3, 4, 5, 6, 7]);
  });

  group('mask', () {
    test('round-trips every single day', () {
      for (final day in allDays) {
        final schedule = Schedule.fromWeekdays({day});
        expect(schedule.toMask(), 1 << (day - 1));
        expect(Schedule.fromMask(schedule.toMask()), schedule);
      }
    });

    test('Mon/Wed/Fri is 21', () {
      final schedule = Schedule.fromWeekdays(const {1, 3, 5});
      expect(schedule.toMask(), 21);
      expect(Schedule.fromMask(21), schedule);
    });

    test('127 is daily', () {
      expect(const DailySchedule().toMask(), 127);
      expect(Schedule.fromMask(127), isA<DailySchedule>());
    });

    test('fromMask throws on 0 and 128', () {
      expect(() => Schedule.fromMask(0), throwsArgumentError);
      expect(() => Schedule.fromMask(128), throwsArgumentError);
    });
  });

  test('equality is by days', () {
    expect(
      Schedule.fromWeekdays(const {1, 3}),
      Schedule.fromWeekdays(const {3, 1}),
    );
    expect(
      Schedule.fromWeekdays(const {1, 3}).hashCode,
      Schedule.fromWeekdays(const {3, 1}).hashCode,
    );
    expect(
      Schedule.fromWeekdays(const {1, 3}),
      isNot(Schedule.fromWeekdays(const {1})),
    );
    expect(Schedule.fromWeekdays(allDays), const DailySchedule());
  });
}
