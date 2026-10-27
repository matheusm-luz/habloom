import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/domain/today_board.dart';
import 'package:habloom/features/habits/domain/today_sections.dart';
import 'package:habloom/features/streaks/domain/streak_calculator.dart';

void main() {
  final instant = DateTime.utc(2026, 10);
  // Thursday.
  final today = LocalDate(2026, 10, 15);
  final monWedFri = Schedule.fromWeekdays(const {1, 3, 5});
  final tueThu = Schedule.fromWeekdays(const {2, 4});

  Habit habit(
    String id, {
    Schedule schedule = const DailySchedule(),
    LocalDate? startDate,
    bool archived = false,
  }) => Habit(
    id: id,
    name: id,
    icon: HabitIcon.defaultIcon,
    schedule: schedule,
    startDate: startDate ?? LocalDate(2026, 10, 1),
    sortOrder: 0,
    createdAt: instant,
    updatedAt: instant,
    archivedAt: archived ? instant : null,
  );

  Set<LocalDate> days(List<int> octoberDays) => {
    for (final day in octoberDays) LocalDate(2026, 10, day),
  };

  TodayBoard board(List<Habit> habits, Map<String, Set<LocalDate>> done) =>
      TodayBoard.from(TodaySections.from(habits, today), done, today);

  test('only scheduled habits get a TodayHabit, in the same order', () {
    final result = board([
      habit('c'),
      habit('other', schedule: monWedFri),
      habit('archived', archived: true),
      habit('a'),
    ], const {});
    expect([for (final h in result.scheduled) h.habit.id], ['c', 'a']);
    expect(result.sections.otherDays.single.id, 'other');
    expect(result.sections.archived.single.id, 'archived');
  });

  test('doneToday reflects today in the completed dates', () {
    final result = board(
      [habit('a'), habit('b')],
      {
        'a': days([15]),
        'b': days([14]),
      },
    );
    expect(result.scheduled[0].doneToday, isTrue);
    expect(result.scheduled[1].doneToday, isFalse);
  });

  test("each streak uses the habit's own schedule and start date", () {
    final result = board(
      [
        habit('daily', startDate: LocalDate(2026, 10, 12)),
        habit('tueThu', schedule: tueThu),
        habit('late', startDate: LocalDate(2026, 10, 14)),
      ],
      {
        'daily': days([12, 13, 14]),
        // Tue/Thu: 6, 8, 13 done; Mon 12 is not scheduled.
        'tueThu': days([6, 8, 12, 13]),
        // A check-in before the start date is ignored.
        'late': days([13, 14]),
      },
    );
    final byId = {for (final h in result.scheduled) h.habit.id: h.streak};
    expect(byId['daily']!.streak, 3);
    // Thu 1 is missed before any done day; Tue 6, Thu 8, Tue 13 are done.
    expect(byId['tueThu']!.streak, 3);
    expect(byId['late']!.streak, 1);
  });

  test('progress counts scheduled habits only', () {
    final result = board(
      [
        habit('a'),
        habit('b'),
        habit('other', schedule: monWedFri),
        habit('archived', archived: true),
      ],
      {
        'a': days([15]),
        'other': days([15]),
        'archived': days([15]),
      },
    );
    expect(result.progress, const DailyProgress(done: 1, total: 2));
  });

  test('a habit without check-ins has streak 0', () {
    final result = board([habit('a')], const {});
    expect(result.scheduled.single.streak, StreakStatus.none);
    expect(result.scheduled.single.doneToday, isFalse);
  });
}
