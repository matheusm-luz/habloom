import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_draft.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

void main() {
  const allDays = {1, 2, 3, 4, 5, 6, 7};
  final instant = DateTime.utc(2026, 10, 15);

  Habit habit(Schedule schedule) => Habit(
    id: 'h1',
    name: 'Ler',
    icon: HabitIcon.reading,
    schedule: schedule,
    startDate: LocalDate(2026, 10, 15),
    sortOrder: 0,
    createdAt: instant,
    updatedAt: instant,
  );

  test('initial has an empty name, the default icon and every day', () {
    final draft = HabitDraft.initial();
    expect(draft.name, '');
    expect(draft.icon, HabitIcon.defaultIcon);
    expect(draft.mode, ScheduleMode.daily);
    expect(draft.weekdays, allDays);
  });

  group('fromHabit', () {
    test('copies a daily habit', () {
      final draft = HabitDraft.fromHabit(habit(const DailySchedule()));
      expect(draft.name, 'Ler');
      expect(draft.icon, HabitIcon.reading);
      expect(draft.mode, ScheduleMode.daily);
      expect(draft.weekdays, allDays);
    });

    test('copies a weekday habit', () {
      final draft = HabitDraft.fromHabit(
        habit(Schedule.fromWeekdays(const {1, 3, 5})),
      );
      expect(draft.mode, ScheduleMode.specific);
      expect(draft.weekdays, {1, 3, 5});
    });
  });

  group('validation', () {
    test('nameIsValid uses HabitName', () {
      expect(HabitDraft.initial().nameIsValid, isFalse);
      expect(HabitDraft.initial().copyWith(name: '   ').nameIsValid, isFalse);
      expect(HabitDraft.initial().copyWith(name: ' Ler ').nameIsValid, isTrue);
      expect(
        HabitDraft.initial().copyWith(name: 'a' * 61).nameIsValid,
        isFalse,
      );
    });

    test('weekdaysAreValid is false only in specific mode with no day', () {
      final draft = HabitDraft.initial();
      expect(draft.weekdaysAreValid, isTrue);
      expect(draft.copyWith(weekdays: const {}).weekdaysAreValid, isTrue);
      expect(
        draft.copyWith(mode: ScheduleMode.specific).weekdaysAreValid,
        isTrue,
      );
      expect(
        draft
            .copyWith(mode: ScheduleMode.specific, weekdays: const {})
            .weekdaysAreValid,
        isFalse,
      );
    });

    test('isValid needs both a valid name and valid weekdays', () {
      final named = HabitDraft.initial().copyWith(name: 'Ler');
      expect(named.isValid, isTrue);
      expect(HabitDraft.initial().isValid, isFalse);
      expect(
        named.copyWith(mode: ScheduleMode.specific, weekdays: const {}).isValid,
        isFalse,
      );
    });
  });

  group('toSchedule', () {
    test('daily mode gives a DailySchedule', () {
      expect(HabitDraft.initial().toSchedule(), const DailySchedule());
    });

    test('specific mode with all 7 days gives a DailySchedule', () {
      final draft = HabitDraft.initial().copyWith(mode: ScheduleMode.specific);
      expect(draft.toSchedule(), isA<DailySchedule>());
    });

    test('specific mode gives the selected weekdays', () {
      final draft = HabitDraft.initial().copyWith(
        mode: ScheduleMode.specific,
        weekdays: const {1, 3, 5},
      );
      expect(draft.toSchedule(), Schedule.fromWeekdays(const {1, 3, 5}));
    });
  });

  test('equality compares weekdays by value', () {
    expect(
      HabitDraft.initial().copyWith(weekdays: {3, 1}),
      HabitDraft.initial().copyWith(weekdays: {1, 3}),
    );
  });
}
