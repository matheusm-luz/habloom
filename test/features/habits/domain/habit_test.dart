import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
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

  group('archivedOn', () {
    test('is null for an active habit', () {
      expect(habit().archivedOn, isNull);
    });

    test('is the local date of archivedAt', () {
      final archivedAt = DateTime(2026, 10, 20, 9).toUtc();
      expect(habit(archivedAt: archivedAt).archivedOn, LocalDate(2026, 10, 20));
    });

    test('does not shift late in the local day', () {
      final archivedAt = DateTime(2026, 10, 20, 23, 50).toUtc();
      expect(habit(archivedAt: archivedAt).archivedOn, LocalDate(2026, 10, 20));
    });
  });

  group('countsOn', () {
    // Archived on Wednesday 2026-10-21.
    final archived = habit(archivedAt: DateTime(2026, 10, 21, 9).toUtc());

    test('is false before the start date', () {
      expect(habit().countsOn(LocalDate(2026, 10, 12)), isFalse);
    });

    test('is false on an unscheduled weekday', () {
      expect(habit().countsOn(LocalDate(2026, 10, 15)), isFalse);
    });

    test('is true on a scheduled day before the archive date', () {
      expect(archived.countsOn(LocalDate(2026, 10, 19)), isTrue);
    });

    test('is false on the archive date and after', () {
      expect(archived.countsOn(LocalDate(2026, 10, 21)), isFalse);
      expect(archived.countsOn(LocalDate(2026, 10, 23)), isFalse);
    });

    test('an active habit counts on every scheduled day from its start', () {
      for (var i = 0; i < 28; i++) {
        final date = LocalDate(2026, 10, 14).plusDays(i);
        expect(habit().countsOn(date), habit().isScheduledOn(date));
      }
    });
  });

  test('equality is by value', () {
    expect(habit(), habit());
    expect(habit().copyWith(name: 'Correr'), isNot(habit()));
  });

  group('reminderTime', () {
    test('defaults to null', () {
      expect(habit().reminderTime, isNull);
    });

    test('takes part in equality and copyWith', () {
      final withReminder = habit().copyWith(
        reminderTime: const LocalTime(7, 30),
      );
      expect(withReminder.reminderTime, const LocalTime(7, 30));
      expect(withReminder, isNot(habit()));
      expect(
        withReminder,
        habit().copyWith(reminderTime: const LocalTime(7, 30)),
      );
      expect(withReminder.copyWith(reminderTime: null), habit());
    });
  });
}
