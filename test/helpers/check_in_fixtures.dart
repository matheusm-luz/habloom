import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/data/drift_check_in_repository.dart';
import 'package:habloom/features/habits/domain/habit.dart';

import 'habit_fixtures.dart';

/// Checks [habit] on each of [dates] in [db] through the real repository.
/// Each date must not be checked yet, or the toggle un-checks it.
Future<void> seedCheckIns(
  AppDatabase db,
  Habit habit,
  Iterable<LocalDate> dates, {
  Clock? clock,
}) async {
  final repository = DriftCheckInRepository(
    db.checkInsDao,
    clock ?? FixedClock(fixtureNow),
    UuidV7IdGenerator(),
  );
  for (final date in dates) {
    await repository.toggle(habit.id, date);
  }
}

/// Checks [habit] on [date] in [db] through the real repository.
Future<void> seedCheckIn(AppDatabase db, Habit habit, LocalDate date) =>
    seedCheckIns(db, habit, [date]);
