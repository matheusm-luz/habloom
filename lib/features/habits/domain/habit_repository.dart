import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

/// Stores habits. Implementations set ids and timestamps themselves.
///
/// Names passed in must already be normalized and valid (see `HabitName`);
/// an invalid name is rejected with an error.
abstract interface class HabitRepository {
  /// Every non-deleted habit, active and archived, ordered by
  /// [Habit.sortOrder]. Emits again after each write.
  Stream<List<Habit>> watchAll();

  /// The habit with [id], or `null` if it does not exist or is soft-deleted.
  Stream<Habit?> watchById(String id);

  /// Every non-deleted habit, as [watchAll], read once.
  Future<List<Habit>> getAll();

  /// The habit with [id], as [watchById], read once.
  Future<Habit?> getById(String id);

  /// Creates an active habit placed after every existing habit, and returns
  /// it. [reminderTime] `null` means no reminder.
  Future<Habit> create({
    required String name,
    required HabitIcon icon,
    required Schedule schedule,
    required LocalDate startDate,
    LocalTime? reminderTime,
  });

  /// Changes a habit's name, icon, schedule and reminder (`null` clears it).
  /// Its start date, creation time, order and archived state stay as they
  /// are.
  Future<void> update(
    String id, {
    required String name,
    required HabitIcon icon,
    required Schedule schedule,
    required LocalTime? reminderTime,
  });

  /// Sets `archived_at`, keeping the start date and order.
  Future<void> archive(String id);

  /// Clears `archived_at`, keeping the start date and order.
  Future<void> restore(String id);

  /// Soft-deletes the habit: sets `deleted_at` and keeps the row. The habit
  /// is then left out of [watchAll] and [watchById].
  Future<void> softDelete(String id);

  /// Whether any habit row exists, archived and soft-deleted included.
  /// Tells a device that already has data from a fresh install.
  Future<bool> hasAnyRow();

  /// Rewrites the order: [ids] must hold every non-deleted habit id, and each
  /// habit gets its index as `sort_order`. Runs in one transaction.
  Future<void> saveOrder(List<String> ids);
}
