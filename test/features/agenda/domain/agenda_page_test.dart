import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/agenda/domain/agenda_page.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/agenda/domain/month_grid.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/domain/today_board.dart';
import 'package:habloom/features/habits/domain/today_sections.dart';

void main() {
  final instant = DateTime.utc(2026, 8);
  // Thursday.
  final today = LocalDate(2026, 10, 15);
  final october = YearMonth(2026, 10);
  final monWedFri = Schedule.fromWeekdays(const {1, 3, 5});

  LocalDate oct(int day) => LocalDate(2026, 10, day);

  Habit habit(
    String id, {
    Schedule schedule = const DailySchedule(),
    LocalDate? startDate,
    LocalDate? archivedOn,
  }) => Habit(
    id: id,
    name: id,
    icon: HabitIcon.defaultIcon,
    schedule: schedule,
    startDate: startDate ?? LocalDate(2026, 10, 1),
    sortOrder: 0,
    createdAt: instant,
    updatedAt: instant,
    // A local instant, so the archive date is the same in any time zone.
    archivedAt: archivedOn == null
        ? null
        : DateTime(
            archivedOn.year,
            archivedOn.month,
            archivedOn.day,
            9,
          ).toUtc(),
  );

  AgendaPage page(
    List<Habit> habits, {
    Map<String, Set<LocalDate>> completed = const {},
    YearMonth? month,
    LocalDate? selected,
    LocalDate? on,
  }) => AgendaPage.from(
    habits: habits,
    completedDates: completed,
    today: on ?? today,
    month: month ?? october,
    selected: selected,
  );

  GardenDay dayOf(AgendaPage page, LocalDate date) =>
      page.cells.firstWhere((cell) => cell?.date == date)!;

  group('AgendaRange', () {
    test('runs from the earliest start month to the current month', () {
      final range = AgendaRange.from([
        habit('a', startDate: LocalDate(2026, 8, 10), archivedOn: oct(1)),
        habit('b'),
      ], today);
      expect(range.first, YearMonth(2026, 8));
      expect(range.last, october);
    });

    test('is the current month only with no habits', () {
      expect(
        AgendaRange.from(const [], today),
        AgendaRange(first: october, last: october),
      );
    });

    test('is the current month only for a habit started today', () {
      expect(
        AgendaRange.from([habit('a', startDate: today)], today),
        AgendaRange(first: october, last: october),
      );
    });

    test('clamp moves a month into the range', () {
      final range = AgendaRange(first: YearMonth(2026, 8), last: october);
      expect(range.clamp(YearMonth(2026, 7)), YearMonth(2026, 8));
      expect(range.clamp(YearMonth(2026, 11)), october);
      expect(range.clamp(YearMonth(2026, 9)), YearMonth(2026, 9));
    });
  });

  group('AgendaPage cells', () {
    test('follow monthGridCells with a GardenDay per date', () {
      final result = page([habit('a')]);
      final grid = monthGridCells(october);
      expect(result.cells.length, grid.length);
      for (var i = 0; i < grid.length; i++) {
        expect(result.cells[i]?.date, grid[i]);
      }
    });

    test('isToday only on today, isFuture after it with no level', () {
      final result = page([habit('a')]);
      expect(
        result.cells.whereType<GardenDay>().where((d) => d.isToday).single.date,
        today,
      );
      expect(dayOf(result, oct(15)).isFuture, isFalse);
      expect(dayOf(result, oct(15)).level, GardenLevel.soil);
      for (var day = 16; day <= 31; day++) {
        expect(dayOf(result, oct(day)).isFuture, isTrue);
        expect(dayOf(result, oct(day)).level, isNull);
      }
      expect(dayOf(result, oct(14)).isFuture, isFalse);
    });

    test('progress and level per date', () {
      final result = page(
        [habit('a'), habit('b')],
        completed: {
          'a': {oct(13), oct(14)},
          'b': {oct(14)},
        },
      );
      expect(
        dayOf(result, oct(12)).progress,
        const DailyProgress(done: 0, total: 2),
      );
      expect(dayOf(result, oct(12)).level, GardenLevel.soil);
      expect(dayOf(result, oct(13)).level, GardenLevel.leaves);
      expect(dayOf(result, oct(14)).level, GardenLevel.flower);
    });

    test('ignores check-ins where the habit does not count (AC2)', () {
      final result = page(
        [
          // Mon/Wed/Fri from Wed 7 Oct, archived on Mon 12 Oct.
          habit(
            'a',
            schedule: monWedFri,
            startDate: oct(7),
            archivedOn: oct(12),
          ),
        ],
        completed: {
          'a': {oct(5), oct(8), oct(12), oct(14)},
        },
      );
      const none = DailyProgress(done: 0, total: 0);
      expect(dayOf(result, oct(5)).progress, none); // before the start
      expect(dayOf(result, oct(8)).progress, none); // Thursday
      expect(dayOf(result, oct(12)).progress, none); // archive date
      expect(dayOf(result, oct(14)).progress, none); // after it
      expect(
        dayOf(result, oct(9)).progress,
        const DailyProgress(done: 0, total: 1),
      );
    });

    test('an archived habit counts before its archive date only (AC11)', () {
      final archived = habit('a', archivedOn: oct(10));
      final result = page([archived]);
      expect(dayOf(result, oct(9)).progress.total, 1);
      expect(dayOf(result, oct(10)).progress.total, 0);
      expect(dayOf(result, oct(11)).progress.total, 0);

      final restored = page([archived.copyWith(archivedAt: null)]);
      for (var day = 1; day <= 31; day++) {
        expect(dayOf(restored, oct(day)).progress.total, 1);
      }
    });

    test("today's progress equals Today's (AC3)", () {
      final habits = [
        habit('daily'),
        habit('mwf', schedule: monWedFri),
        habit('tueThu', schedule: Schedule.fromWeekdays(const {2, 4})),
        habit('archivedToday', archivedOn: today),
        habit('archivedLastWeek', archivedOn: oct(8)),
        habit('future', startDate: oct(20)),
      ];
      final completed = {
        'daily': {today},
        'archivedToday': {today},
        'archivedLastWeek': {today},
        'future': {today},
      };
      final board = TodayBoard.from(
        TodaySections.from(habits, today),
        completed,
        today,
      );
      expect(
        dayOf(page(habits, completed: completed), today).progress,
        board.progress,
      );
      expect(board.progress, const DailyProgress(done: 1, total: 2));
    });
  });

  group('floweredDays (AC4)', () {
    test('counts only flower dates up to today', () {
      final result = page(
        [habit('a'), habit('b')],
        completed: {
          'a': {oct(1), oct(2), oct(3), oct(15)},
          'b': {oct(1), oct(3), oct(15), oct(16)},
        },
      );
      // 1, 3 and 15 are flower; 2 is leaves; 16 is in the future.
      expect(dayOf(result, oct(2)).level, GardenLevel.leaves);
      expect(dayOf(result, oct(15)).level, GardenLevel.flower);
      expect(result.floweredDays, 3);
    });

    test('is 0 without check-ins', () {
      expect(page([habit('a')]).floweredDays, 0);
    });
  });

  group('selected day details', () {
    final habits = [
      habit('c'),
      habit('a', schedule: monWedFri),
      habit('archived', archivedOn: oct(10)),
      habit('b'),
    ];
    final completed = {
      'c': {oct(14), oct(7)},
      'archived': {oct(5)},
    };

    DayDetails details(LocalDate date) =>
        page(habits, completed: completed, selected: date).selected!;

    test('rows in user order with done and missed on a past date', () {
      final result = details(oct(14));
      expect(result.day.date, oct(14));
      expect([for (final r in result.rows) r.habit.id], ['c', 'a', 'b']);
      expect(
        [for (final r in result.rows) r.state],
        [AgendaRowState.done, AgendaRowState.missed, AgendaRowState.missed],
      );
      expect(result.rows.every((r) => r.editable), isTrue);
      expect(result.hasEditableRows, isTrue);
    });

    test('today unchecked rows are pending', () {
      final result = details(today);
      expect([for (final r in result.rows) r.habit.id], ['c', 'b']);
      expect(
        result.rows.map((r) => r.state),
        everyElement(AgendaRowState.pending),
      );
    });

    test('future rows are scheduled and not editable', () {
      final result = details(oct(16));
      expect([for (final r in result.rows) r.habit.id], ['c', 'a', 'b']);
      expect(
        result.rows.map((r) => r.state),
        everyElement(AgendaRowState.scheduled),
      );
      expect(result.hasEditableRows, isFalse);
      expect(result.day.level, isNull);
    });

    test('editable follows CheckInWindow', () {
      expect(
        details(oct(8)).rows.where((r) => r.habit.id != 'archived'),
        everyElement(
          isA<AgendaRow>().having((r) => r.editable, 'editable', isTrue),
        ),
      );
      expect(details(oct(7)).rows.any((r) => r.editable), isFalse);
      final archivedRow = details(oct(5)).rows
          .singleWhere((r) => r.habit.id == 'archived');
      expect(archivedRow.state, AgendaRowState.done);
      expect(archivedRow.editable, isFalse);
    });

    test('is null with no selected date or a date outside the month', () {
      expect(page(habits).selected, isNull);
      expect(page(habits, selected: LocalDate(2026, 9, 30)).selected, isNull);
    });
  });

  group('month', () {
    final habits = [habit('a', startDate: LocalDate(2026, 8, 10))];

    test('is clamped into the range', () {
      expect(page(habits, month: YearMonth(2026, 7)).month, YearMonth(2026, 8));
      expect(page(habits, month: YearMonth(2026, 12)).month, october);
    });

    test('canShowPrevious / canShowNext at both ends', () {
      final first = page(habits, month: YearMonth(2026, 8));
      expect(first.canShowPrevious, isFalse);
      expect(first.canShowNext, isTrue);
      final middle = page(habits, month: YearMonth(2026, 9));
      expect(middle.canShowPrevious, isTrue);
      expect(middle.canShowNext, isTrue);
      final last = page(habits);
      expect(last.canShowPrevious, isTrue);
      expect(last.canShowNext, isFalse);
      final empty = page(const []);
      expect(empty.canShowPrevious, isFalse);
      expect(empty.canShowNext, isFalse);
    });

    test('hasHabits', () {
      expect(page(habits).hasHabits, isTrue);
      expect(page(const []).hasHabits, isFalse);
    });
  });
}
