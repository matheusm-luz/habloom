import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/metrics_board.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/domain/today_board.dart';
import 'package:habloom/features/habits/domain/today_sections.dart';
import 'package:habloom/features/metrics/domain/completion_tally.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';

void main() {
  final instant = DateTime.utc(2026, 8);
  // Thursday. Semana = 9–15 Oct.
  final today = LocalDate(2026, 10, 15);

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
    startDate: startDate ?? LocalDate(2026, 8, 1),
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

  /// Every date from [first] to [last].
  Set<LocalDate> span(LocalDate first, LocalDate last) => {
    for (var d = first; !d.isAfter(last); d = d.plusDays(1)) d,
  };

  MetricsBoard board(
    List<Habit> habits, {
    Map<String, Set<LocalDate>> completed = const {},
    MetricsPeriod period = MetricsPeriod.week,
  }) => MetricsBoard.from(
    habits: habits,
    completedDates: completed,
    today: today,
    period: period,
  );

  test('AC1: check-ins where the habit does not count change nothing', () {
    // Mon/Wed/Fri from 12 Oct, archived on 14 Oct: counts on 12 Oct only.
    final target = habit(
      'a',
      schedule: Schedule.fromWeekdays(const {1, 3, 5}),
      startDate: oct(12),
      archivedOn: oct(14),
    );
    final clean = board(
      [target],
      completed: {
        'a': {oct(12)},
      },
    );
    final noisy = board(
      [target],
      completed: {
        // 9 Oct before the start; 13 Oct unscheduled; 14 Oct the archive
        // date; 16 Oct after it.
        'a': {oct(9), oct(12), oct(13), oct(14), oct(16)},
      },
    );
    expect(clean.summary.tally, const CompletionTally(done: 1, counted: 1));
    expect(noisy.summary.checkIns, clean.summary.checkIns);
    expect(noisy.summary.tally, clean.summary.tally);
    expect(
      noisy.summary.points.map((p) => p.percent),
      clean.summary.points.map((p) => p.percent),
    );
  });

  test('AC5: rows use the selected period', () {
    // Done every day of this week, none of the five weeks before.
    final completed = {'a': span(oct(9), oct(15))};
    final habits = [habit('a', startDate: LocalDate(2026, 9, 28))];
    expect(board(habits, completed: completed).rows.single.percent, 100);
    // 28 Sep … 15 Oct: 18 counted, 7 done.
    expect(
      board(
        habits,
        completed: completed,
        period: MetricsPeriod.month,
      ).rows.single.percent,
      39,
    );
  });

  test('AC5: rows sort by rate, empty last, ties in user order', () {
    // Week of 9–15 Oct with today checked: 7 counted days for each habit.
    Set<LocalDate> doneDays(int count) => span(oct(16 - count), oct(15));
    final result = board(
      [
        habit('empty', startDate: today),
        habit('71-first'),
        habit('86'),
        habit('71-second'),
        habit('100'),
      ],
      completed: {
        '71-first': doneDays(5),
        '86': doneDays(6),
        '71-second': doneDays(5),
        '100': doneDays(7),
      },
    );
    expect(
      [for (final r in result.rows) (r.habit.id, r.percent)],
      [
        ('100', 100),
        ('86', 86),
        ('71-first', 71),
        ('71-second', 71),
        ('empty', null),
      ],
    );
  });

  test('archived habits count in the summary but get no row', () {
    final result = board(
      [
        habit('active', startDate: today),
        habit('archived', archivedOn: oct(12)),
      ],
      completed: {
        'archived': {oct(9), oct(10)},
      },
    );
    expect(result.rows.map((r) => r.habit.id), ['active']);
    // 9, 10 and 11 Oct, before the archive date.
    expect(result.summary.tally, const CompletionTally(done: 2, counted: 3));
  });

  test('a habit created today and unchecked has no rate', () {
    final result = board([habit('a', startDate: today)]);
    expect(result.rows.single.percent, isNull);
    expect(result.summary.hasData, isFalse);
  });

  test("each row's streak is Today's streak", () {
    final habits = [habit('a'), habit('b'), habit('c', startDate: today)];
    final completed = {
      'a': span(oct(1), oct(15)),
      'b': span(oct(1), oct(10)),
      'c': <LocalDate>{},
    };
    final todayBoard = TodayBoard.from(
      TodaySections.from(habits, today),
      completed,
      today,
    );
    final rows = board(habits, completed: completed).rows;
    for (final h in todayBoard.scheduled) {
      final row = rows.firstWhere((r) => r.habit.id == h.habit.id);
      expect(row.streak, h.streak.streak, reason: h.habit.id);
    }
    expect(rows.firstWhere((r) => r.habit.id == 'a').streak, 15);
  });

  test('hasHabits counts archived habits', () {
    expect(board(const []).hasHabits, isFalse);
    expect(board([habit('a', archivedOn: oct(1))]).hasHabits, isTrue);
  });

  test('AC6: the insight only looks at active habits', () {
    // Both miss every day; the archived one is first in the user order.
    final archived = habit('archived', archivedOn: oct(14));
    final active = habit(
      'active',
      schedule: Schedule.fromWeekdays(const {DateTime.friday}),
    );
    final result = board([archived, active]);
    expect(
      result.insight,
      MetricsInsight(habit: active, weekday: DateTime.friday),
    );
  });

  test('no insight without a qualifying pair', () {
    final result = board(
      [habit('a')],
      completed: {'a': span(LocalDate(2026, 8, 1), today)},
    );
    expect(result.insight, isNull);
  });
}
