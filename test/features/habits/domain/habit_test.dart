import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

void main() {
  final created = DateTime.utc(2026, 10, 14, 12);

  // Wednesday 2026-10-14, Mon/Wed/Fri.
  Habit habit({DateTime? archivedAt}) => Habit(
    id: 'h1',
    name: 'Ler',
    icon: HabitIcon.reading,
    schedule: Schedule.fromWeekdays(const {1, 3, 5}),
    startDate: LocalDate(2026, 10, 14),
    sortOrder: 0,
    archivedAt: archivedAt,
    createdAt: created,
    updatedAt: created,
  );

  test('isArchived follows archivedAt', () {
    expect(habit().isArchived, isFalse);
    expect(habit(archivedAt: created).isArchived, isTrue);
  });

  group('isScheduledOn', () {
    test('is false before the start date', () {
      // Monday 2026-10-12 is in the schedule but before the start date.
      expect(habit().isScheduledOn(LocalDate(2026, 10, 12)), isFalse);
    });

    test('is true on the start date', () {
      expect(habit().isScheduledOn(LocalDate(2026, 10, 14)), isTrue);
    });

    test("follows the schedule's weekdays after the start date", () {
      expect(habit().isScheduledOn(LocalDate(2026, 10, 15)), isFalse); // Thu
      expect(habit().isScheduledOn(LocalDate(2026, 10, 16)), isTrue); // Fri
      expect(habit().isScheduledOn(LocalDate(2026, 10, 17)), isFalse); // Sat
      expect(habit().isScheduledOn(LocalDate(2026, 10, 19)), isTrue); // Mon
    });
  });

  test('equality is by value', () {
    expect(habit(), habit());
    expect(habit().copyWith(name: 'Correr'), isNot(habit()));
  });
}
