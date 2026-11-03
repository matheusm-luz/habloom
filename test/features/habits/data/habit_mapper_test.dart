import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/data/habit_mapper.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

void main() {
  final created = DateTime.utc(2026, 10, 15, 12);
  final updated = DateTime.utc(2026, 10, 16, 8);

  Habit habit({required Schedule schedule, DateTime? archivedAt}) => Habit(
    id: '0199f0c4-0000-7000-8000-000000000001',
    name: 'Ler',
    icon: HabitIcon.reading,
    schedule: schedule,
    startDate: LocalDate(2026, 10, 15),
    sortOrder: 3,
    createdAt: created,
    updatedAt: updated,
    archivedAt: archivedAt,
  );

  final cases = {
    'daily': habit(schedule: const DailySchedule()),
    'weekdays': habit(schedule: Schedule.fromWeekdays(const {1, 3, 5})),
    'archived daily': habit(
      schedule: const DailySchedule(),
      archivedAt: updated,
    ),
    'archived weekdays': habit(
      schedule: Schedule.fromWeekdays(const {6, 7}),
      archivedAt: updated,
    ),
  };

  for (final MapEntry(key: description, :value) in cases.entries) {
    test('$description round-trips Habit -> row -> Habit', () {
      final row = HabitMapper.toRow(value);
      expect(HabitMapper.fromRow(row), value);
      expect(row.deletedAt, isNull);
    });
  }

  test('a daily habit is stored as daily with mask 127', () {
    final row = HabitMapper.toRow(habit(schedule: const DailySchedule()));
    expect(row.scheduleType, 'daily');
    expect(row.weekdaysMask, 127);
  });

  test('a weekday habit is stored as weekdays with its mask', () {
    final row = HabitMapper.toRow(
      habit(schedule: Schedule.fromWeekdays(const {1, 3, 5})),
    );
    expect(row.scheduleType, 'weekdays');
    expect(row.weekdaysMask, 21);
  });

  test('stores the icon key', () {
    final row = HabitMapper.toRow(habit(schedule: const DailySchedule()));
    expect(row.iconKey, 'reading');
  });

  test('an unknown icon_key falls back to the default icon', () {
    final row = HabitMapper.toRow(habit(schedule: const DailySchedule()))
        .copyWith(iconKey: 'rocket');
    expect(HabitMapper.fromRow(row).icon, HabitIcon.defaultIcon);
  });

  test('reads a row with columns set directly', () {
    final row = HabitRow(
      id: 'h1',
      createdAt: created,
      updatedAt: created,
      name: 'Correr',
      iconKey: 'workout',
      scheduleType: 'weekdays',
      weekdaysMask: 64,
      startDate: LocalDate(2026, 10, 18),
      sortOrder: 0,
    );
    final value = HabitMapper.fromRow(row);
    expect(value.icon, HabitIcon.workout);
    expect(value.schedule, Schedule.fromWeekdays(const {7}));
    expect(value.isArchived, isFalse);
    expect(value.reminderTime, isNull);
  });

  test('maps reminder_time to reminderTime and back', () {
    final withReminder = habit(schedule: const DailySchedule())
        .copyWith(reminderTime: const LocalTime(7, 30));
    final row = HabitMapper.toRow(withReminder);
    expect(row.reminderTime, const LocalTime(7, 30));
    expect(HabitMapper.fromRow(row), withReminder);
  });
}
