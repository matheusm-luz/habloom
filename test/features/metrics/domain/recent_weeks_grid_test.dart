import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/metrics/domain/recent_weeks_grid.dart';

bool daily(LocalDate _) => true;

bool monWedFri(LocalDate date) => const {1, 3, 5}.contains(date.weekday);

void main() {
  List<DayCell> grid({
    required LocalDate today,
    LocalDate? startDate,
    Set<LocalDate> completed = const {},
    bool Function(LocalDate) isScheduled = daily,
  }) => recentWeeksGrid(
    startDate: startDate ?? LocalDate(2026, 1, 1),
    isScheduled: isScheduled,
    completedDates: completed,
    today: today,
  );

  DayCell cellOn(List<DayCell> cells, LocalDate date) =>
      cells.singleWhere((c) => c.date == date);

  group('AC8: shape', () {
    final todays = <(String, LocalDate)>[
      ('a Thursday', LocalDate(2026, 10, 15)),
      ('a Monday', LocalDate(2026, 10, 12)),
      ('a Sunday', LocalDate(2026, 10, 18)),
      ('across a month boundary', LocalDate(2026, 11, 2)),
      ('across a year boundary', LocalDate(2027, 1, 3)),
    ];

    for (final (description, today) in todays) {
      test('today on $description', () {
        final cells = grid(today: today);
        expect(cells, hasLength(42));
        for (var i = 0; i < cells.length; i += 7) {
          expect(
            cells[i].date.weekday,
            DateTime.monday,
            reason: 'row ${i ~/ 7}',
          );
        }
        for (var i = 1; i < cells.length; i++) {
          expect(cells[i].date, cells[i - 1].date.plusDays(1));
        }
        expect(cells.first.date, today.mondayOfWeek.minusDays(35));
        expect(cells.where((c) => c.isToday).single.date, today);
        expect(cells.indexWhere((c) => c.isToday), greaterThanOrEqualTo(35));
      });
    }
  });

  group('AC8: states', () {
    // Thursday.
    final today = LocalDate(2026, 10, 15);
    final startDate = LocalDate(2026, 10, 1);

    test('done, missed, pending, before start and after today', () {
      final cells = grid(
        today: today,
        startDate: startDate,
        completed: {
          LocalDate(2026, 9, 30), // Before the start date.
          LocalDate(2026, 10, 13),
          today.plusDays(1), // Tomorrow.
        },
      );
      expect(cellOn(cells, LocalDate(2026, 10, 13)).state, DayCellState.done);
      expect(cellOn(cells, LocalDate(2026, 10, 14)).state, DayCellState.missed);
      expect(cellOn(cells, today).state, DayCellState.pending);
      expect(
        cellOn(cells, LocalDate(2026, 9, 30)).state,
        DayCellState.notScheduled,
      );
      expect(cellOn(cells, startDate).state, DayCellState.missed);
      expect(cellOn(cells, today.plusDays(1)).state, DayCellState.notScheduled);
      expect(cellOn(cells, today.plusDays(3)).state, DayCellState.notScheduled);
    });

    test('today checked is done', () {
      final cells = grid(
        today: today,
        startDate: startDate,
        completed: {today},
      );
      expect(cellOn(cells, today).state, DayCellState.done);
    });

    test('today unchecked is pending, never missed', () {
      final cells = grid(today: today, startDate: today);
      expect(cellOn(cells, today).state, DayCellState.pending);
      expect(cells.where((c) => c.state == DayCellState.missed), isEmpty);
    });

    test('unscheduled weekdays are not scheduled, even with a check-in', () {
      final cells = grid(
        today: today,
        startDate: startDate,
        isScheduled: monWedFri,
        completed: {LocalDate(2026, 10, 13)}, // Tuesday.
      );
      expect(
        cellOn(cells, LocalDate(2026, 10, 13)).state,
        DayCellState.notScheduled,
      );
      expect(cellOn(cells, LocalDate(2026, 10, 14)).state, DayCellState.missed);
      // Today is a Thursday, not scheduled: not pending.
      expect(cellOn(cells, today).state, DayCellState.notScheduled);
      expect(cellOn(cells, today).isToday, isTrue);
    });
  });
}
