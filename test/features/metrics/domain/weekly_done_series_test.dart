import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/metrics/domain/weekly_done_series.dart';

bool daily(LocalDate _) => true;

bool monWedFri(LocalDate date) => const {1, 3, 5}.contains(date.weekday);

/// The daily dates from [start] through [end].
Set<LocalDate> range(LocalDate start, LocalDate end) => {
  for (var d = start; !d.isAfter(end); d = d.plusDays(1)) d,
};

void main() {
  // Thursday; this week starts on Monday 2026-10-12.
  final today = LocalDate(2026, 10, 15);
  final thisMonday = LocalDate(2026, 10, 12);
  final lastMonday = LocalDate(2026, 10, 5);

  List<WeekDone> series({
    LocalDate? startDate,
    Set<LocalDate> completed = const {},
    bool Function(LocalDate) isScheduled = daily,
    LocalDate? on,
  }) => weeklyDoneSeries(
    startDate: startDate ?? LocalDate(2026, 1, 1),
    isScheduled: isScheduled,
    completedDates: completed,
    today: on ?? today,
  );

  WeekDone weekOf(List<WeekDone> weeks, LocalDate monday) =>
      weeks.singleWhere((w) => w.monday == monday);

  group('AC9: shape', () {
    for (final on in [today, thisMonday, LocalDate(2027, 1, 3)]) {
      test('8 Monday-start weeks ending with the week of $on', () {
        final weeks = series(on: on);
        expect(weeks, hasLength(8));
        expect(weeks.last.monday, on.mondayOfWeek);
        for (var i = 0; i < weeks.length; i++) {
          expect(weeks[i].monday.weekday, DateTime.monday);
          if (i > 0) {
            expect(weeks[i].monday, weeks[i - 1].monday.plusDays(7));
          }
        }
      });
    }
  });

  group('AC9: counts and complete', () {
    test('a full past week is complete', () {
      final week = weekOf(
        series(completed: range(lastMonday, lastMonday.plusDays(6))),
        lastMonday,
      );
      expect(week.done, 7);
      expect(week.scheduled, 7);
      expect(week.complete, isTrue);
    });

    test('a past week with one miss is not complete', () {
      final completed = range(lastMonday, lastMonday.plusDays(6))
        ..remove(lastMonday.plusDays(2));
      final week = weekOf(series(completed: completed), lastMonday);
      expect(week.done, 6);
      expect(week.complete, isFalse);
    });

    test('the current week all done up to today is complete', () {
      final week = series(completed: range(thisMonday, today)).last;
      expect(week.done, 4);
      expect(week.scheduled, 4);
      expect(week.complete, isTrue);
    });

    test('the current week with today pending is not complete', () {
      final week = series(completed: range(thisMonday, today.minusDays(1)))
          .last;
      expect(week.done, 3);
      expect(week.scheduled, 4);
      expect(week.complete, isFalse);
    });

    test('the current week with today unscheduled and earlier days done', () {
      // Mon and Wed done; today (Thu) is not scheduled.
      final week = series(
        isScheduled: monWedFri,
        completed: {thisMonday, thisMonday.plusDays(2)},
      ).last;
      expect(week.done, 2);
      expect(week.scheduled, 2);
      expect(week.complete, isTrue);
    });

    test('the current week with nothing scheduled yet is not complete', () {
      final week = series(startDate: today, isScheduled: monWedFri).last;
      expect(week.scheduled, 0);
      expect(week.complete, isFalse);
    });

    test('a week split by the start date counts only days from the start', () {
      final startDate = lastMonday.plusDays(4); // Friday.
      final weeks = series(
        startDate: startDate,
        completed: range(lastMonday, lastMonday.plusDays(6)),
      );
      final week = weekOf(weeks, lastMonday);
      expect(week.beforeStart, isFalse);
      expect(week.done, 3);
      expect(week.scheduled, 3);
      expect(week.complete, isTrue);
    });

    test('weeks entirely before the start are beforeStart', () {
      final weeks = series(
        startDate: lastMonday,
        completed: range(LocalDate(2026, 9, 1), today),
      );
      final before = weeks.where((w) => w.monday.isBefore(lastMonday));
      expect(before, hasLength(6));
      for (final week in before) {
        expect(week.beforeStart, isTrue);
        expect(week.done, 0);
        expect(week.complete, isFalse);
      }
      expect(weekOf(weeks, lastMonday).beforeStart, isFalse);
    });

    test('ignores check-ins on unscheduled days and after today', () {
      final week = series(
        isScheduled: monWedFri,
        completed: {
          thisMonday,
          thisMonday.plusDays(1), // Tuesday.
          today.plusDays(1), // Tomorrow (Friday).
        },
      ).last;
      expect(week.done, 1);
      expect(week.scheduled, 2);
    });
  });
}
