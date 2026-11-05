import 'package:drift/drift.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/data/habit_mapper.dart';
import 'package:habloom/features/habits/data/habits_dao.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/habit_name.dart';
import 'package:habloom/features/habits/domain/habit_repository.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

/// [HabitRepository] on the Drift `habits` table.
///
/// Every write sets `updated_at` to the clock's current instant, in UTC.
final class DriftHabitRepository implements HabitRepository {
  new(this._dao, this._clock, this._ids);

  final HabitsDao _dao;
  final Clock _clock;
  final IdGenerator _ids;

  DateTime _now() => _clock.now().toUtc();

  @override
  Stream<List<Habit>> watchAll() => _dao.watchAll().map(
    (rows) => List.unmodifiable(rows.map(HabitMapper.fromRow)),
  );

  @override
  Stream<Habit?> watchById(String id) => _dao
      .watchById(id)
      .map((row) => row == null ? null : HabitMapper.fromRow(row));

  @override
  Future<List<Habit>> getAll() async =>
      List.unmodifiable((await _dao.getAll()).map(HabitMapper.fromRow));

  @override
  Future<Habit?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : HabitMapper.fromRow(row);
  }

  @override
  Future<Habit> create({
    required String name,
    required HabitIcon icon,
    required Schedule schedule,
    required LocalDate startDate,
    LocalTime? reminderTime,
  }) async {
    _checkName(name);
    return await _dao.transaction(() async {
      final now = _now();
      final habit = Habit(
        id: _ids.newId(),
        name: name,
        icon: icon,
        schedule: schedule,
        startDate: startDate,
        sortOrder: (await _dao.maxSortOrder() ?? -1) + 1,
        createdAt: now,
        updatedAt: now,
        reminderTime: reminderTime,
      );
      await _dao.insertHabit(HabitMapper.toRow(habit));
      return habit;
    });
  }

  @override
  Future<void> update(
    String id, {
    required String name,
    required HabitIcon icon,
    required Schedule schedule,
    required LocalTime? reminderTime,
  }) async {
    _checkName(name);
    await _update(
      id,
      HabitsCompanion(
        name: Value(name),
        iconKey: Value(icon.key),
        scheduleType: Value(HabitMapper.scheduleTypeOf(schedule)),
        weekdaysMask: Value(schedule.toMask()),
        reminderTime: Value(reminderTime),
      ),
    );
  }

  @override
  Future<void> archive(String id) =>
      _update(id, HabitsCompanion(archivedAt: Value(_now())));

  @override
  Future<void> restore(String id) =>
      _update(id, const HabitsCompanion(archivedAt: Value(null)));

  @override
  Future<void> softDelete(String id) =>
      _update(id, HabitsCompanion(deletedAt: Value(_now())));

  @override
  Future<bool> hasAnyRow() => _dao.hasAnyRow();

  @override
  Future<void> saveOrder(List<String> ids) => _dao.transaction(() async {
    final current = {for (final row in await _dao.getAll()) row.id};
    final given = ids.toSet();
    if (given.length != ids.length ||
        given.length != current.length ||
        !given.containsAll(current)) {
      throw ArgumentError.value(
        ids,
        'ids',
        'Must hold every non-deleted habit id exactly once',
      );
    }
    await _dao.setSortOrders(ids, updatedAt: _now());
  });

  /// Writes [changes] plus `updated_at` to the non-deleted habit [id].
  Future<void> _update(String id, HabitsCompanion changes) async {
    final count = await _dao.updateHabit(
      id,
      changes.copyWith(updatedAt: Value(_now())),
    );
    if (count == 0) throw StateError('No habit with id $id');
  }

  static void _checkName(String name) {
    if (!HabitName.isValid(name) || HabitName.normalize(name) != name) {
      throw ArgumentError.value(
        name,
        'name',
        'Must be trimmed and 1 to ${HabitName.maxLength} characters',
      );
    }
  }
}
