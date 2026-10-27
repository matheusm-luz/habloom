import 'package:drift/drift.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/data/check_ins_table.dart';

part 'check_ins_dao.g.dart';

/// Queries on the `check_ins` table. A live row has no `deleted_at`.
@DriftAccessor(tables: [CheckIns])
class CheckInsDao extends DatabaseAccessor<AppDatabase>
    with _$CheckInsDaoMixin {
  new(super.attachedDatabase);

  /// Live rows of every habit.
  Stream<List<CheckInRow>> watchLive() =>
      (select(checkIns)..where((c) => c.deletedAt.isNull())).watch();

  /// The live row for ([habitId], [date]), or `null`.
  Future<CheckInRow?> findLive(String habitId, LocalDate date) =>
      (select(checkIns)..where(
            (c) =>
                c.habitId.equals(habitId) &
                c.date.equalsValue(date) &
                c.deletedAt.isNull(),
          ))
          .getSingleOrNull();

  /// The soft-deleted row for ([habitId], [date]) with the latest
  /// `deleted_at`, or `null`.
  Future<CheckInRow?> findLatestDeleted(String habitId, LocalDate date) =>
      (select(checkIns)
            ..where(
              (c) =>
                  c.habitId.equals(habitId) &
                  c.date.equalsValue(date) &
                  c.deletedAt.isNotNull(),
            )
            ..orderBy([(c) => OrderingTerm.desc(c.deletedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<void> insertRow(Insertable<CheckInRow> row) =>
      into(checkIns).insert(row);

  /// Writes the present fields of [changes] to the row [id]. Returns the
  /// number of rows changed (0 or 1).
  Future<int> updateRow(String id, CheckInsCompanion changes) =>
      (update(checkIns)..where((c) => c.id.equals(id))).write(changes);
}
