import 'package:drift/drift.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/features/habits/data/habits_table.dart';

part 'habits_dao.g.dart';

/// Queries on the `habits` table. Reads leave out soft-deleted rows.
@DriftAccessor(tables: [Habits])
class HabitsDao extends DatabaseAccessor<AppDatabase> with _$HabitsDaoMixin {
  new(super.attachedDatabase);

  /// Non-deleted rows ordered by `sort_order`.
  Stream<List<HabitRow>> watchAll() =>
      (select(habits)
            ..where((h) => h.deletedAt.isNull())
            ..orderBy([(h) => OrderingTerm.asc(h.sortOrder)]))
          .watch();

  /// The non-deleted row with [id], or `null`.
  Stream<HabitRow?> watchById(String id) => (select(
    habits,
  )..where((h) => h.id.equals(id) & h.deletedAt.isNull())).watchSingleOrNull();

  /// Non-deleted rows ordered by `sort_order`, read once.
  Future<List<HabitRow>> getAll() =>
      (select(habits)
            ..where((h) => h.deletedAt.isNull())
            ..orderBy([(h) => OrderingTerm.asc(h.sortOrder)]))
          .get();

  /// The non-deleted row with [id], or `null`, read once.
  Future<HabitRow?> getById(String id) => (select(
    habits,
  )..where((h) => h.id.equals(id) & h.deletedAt.isNull())).getSingleOrNull();

  /// Whether the table has any row, soft-deleted ones included.
  Future<bool> hasAnyRow() async {
    final query = selectOnly(habits)
      ..addColumns([habits.id])
      ..limit(1);
    return await query.getSingleOrNull() != null;
  }

  /// The highest `sort_order` among non-deleted rows, or `null` if there is
  /// none.
  Future<int?> maxSortOrder() async {
    final max = habits.sortOrder.max();
    final row =
        await (selectOnly(habits)
              ..addColumns([max])
              ..where(habits.deletedAt.isNull()))
            .getSingle();
    return row.read(max);
  }

  Future<void> insertHabit(Insertable<HabitRow> row) =>
      into(habits).insert(row);

  /// Writes the present fields of [changes] to the non-deleted row [id].
  /// Returns the number of rows changed (0 or 1).
  Future<int> updateHabit(String id, HabitsCompanion changes) => (update(
    habits,
  )..where((h) => h.id.equals(id) & h.deletedAt.isNull())).write(changes);

  /// Sets `sort_order` to each id's index in [ids] and `updated_at` to
  /// [updatedAt], in one transaction.
  Future<void> setSortOrders(List<String> ids, {required DateTime updatedAt}) =>
      transaction(() async {
        for (final (index, id) in ids.indexed) {
          await updateHabit(
            id,
            HabitsCompanion(
              sortOrder: Value(index),
              updatedAt: Value(updatedAt),
            ),
          );
        }
      });
}
