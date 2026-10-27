import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/domain/check_in_window.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

void main() {
  final instant = DateTime.utc(2026, 9);
  // Thursday.
  final today = LocalDate(2026, 10, 15);

  Habit habit(Schedule schedule, {LocalDate? startDate}) => Habit(
    id: 'h',
    name: 'Ler',
    icon: HabitIcon.defaultIcon,
    schedule: schedule,
    startDate: startDate ?? LocalDate(2026, 9, 1),
    sortOrder: 0,
    createdAt: instant,
    updatedAt: instant,
  );

  final daily = habit(const DailySchedule());
  final monWedFri = habit(Schedule.fromWeekdays(const {1, 3, 5}));
  final startedYesterday = habit(
    const DailySchedule(),
    startDate: today.minusDays(1),
  );

  final cases = <(String, Habit, LocalDate, bool)>[
    ('today', daily, today, true),
    ('today - 1', daily, today.minusDays(1), true),
    ('today - 7', daily, today.minusDays(7), true),
    ('today - 8', daily, today.minusDays(8), false),
    ('tomorrow', daily, today.plusDays(1), false),
    ('before the start date', startedYesterday, today.minusDays(2), false),
    ('on the start date', startedYesterday, today.minusDays(1), true),
    (
      'unscheduled weekday in the window (Tue)',
      monWedFri,
      today.minusDays(2),
      false,
    ),
    (
      'scheduled weekday in the window (Wed)',
      monWedFri,
      today.minusDays(1),
      true,
    ),
    (
      'scheduled weekday at today - 6 (Fri)',
      monWedFri,
      today.minusDays(6),
      true,
    ),
    (
      'scheduled weekday at today - 8 (Wed)',
      monWedFri,
      today.minusDays(8),
      false,
    ),
  ];

  for (final (description, h, date, expected) in cases) {
    test(description, () {
      expect(
        CheckInWindow.canEdit(habit: h, date: date, today: today),
        expected,
      );
    });
  }

  test('the window is 7 days', () {
    expect(CheckInWindow.days, 7);
  });
}
