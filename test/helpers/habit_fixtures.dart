import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/data/drift_habit_repository.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

/// The instant fixtures are written at, unless a test passes its own clock.
final fixtureNow = DateTime(2026, 10, 1, 8);

/// Creates a habit in [db] through the real repository, placed after the
/// existing ones, and returns it. [startDate] defaults to 2026-10-01, so the
/// habit is scheduled on every later date of its weekdays.
Future<Habit> seedHabit(
  AppDatabase db, {
  required String name,
  HabitIcon icon = HabitIcon.defaultIcon,
  Schedule schedule = const DailySchedule(),
  LocalDate? startDate,
  bool archived = false,
  LocalTime? reminderTime,
  Clock? clock,
}) async {
  final repository = DriftHabitRepository(
    db.habitsDao,
    clock ?? FixedClock(fixtureNow),
    UuidV7IdGenerator(),
  );
  final habit = await repository.create(
    name: name,
    icon: icon,
    schedule: schedule,
    startDate: startDate ?? LocalDate(2026, 10, 1),
    reminderTime: reminderTime,
  );
  if (!archived) return habit;
  await repository.archive(habit.id);
  return (await repository.getById(habit.id))!;
}
