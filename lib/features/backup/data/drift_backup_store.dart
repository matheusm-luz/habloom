import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/features/backup/data/backup_row_mapper.dart';
import 'package:habloom/features/backup/domain/background_runner.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_merge.dart';
import 'package:habloom/features/backup/domain/backup_store.dart';

/// [BackupStore] on the `habits` and `check_ins` tables of [AppDatabase].
///
/// It reads the tables through `core/db` rather than the habits and
/// check-ins DAOs or repositories: those hide tombstones by contract, and a
/// backup needs every row (see docs/architecture/overview.md).
///
/// Merge planning runs on the `run` [BackgroundRunner] (another isolate in
/// the app) while the
/// transaction waits; only the writes touch the database.
final class DriftBackupStore implements BackupStore {
  const new(this._db, {this._run = runInline});

  final AppDatabase _db;
  final BackgroundRunner _run;

  /// The planning task, built here so it captures only plain values.
  static BackupMergePlan Function() _planTask(
    BackupSnapshot local,
    BackupDocument incoming,
    DateTime now,
  ) =>
      () => planMerge(local: local, incoming: incoming, now: now);

  @override
  Future<BackupSnapshot> snapshot() => _db.transaction(_read);

  Future<BackupSnapshot> _read() async {
    final habits = await _db.select(_db.habits).get();
    final checkIns = await _db.select(_db.checkIns).get();
    return BackupSnapshot(
      habits: habits.map(backupHabitFromRow).toList(),
      checkIns: checkIns.map(backupCheckInFromRow).toList(),
    );
  }

  @override
  Future<Set<String>> habitIds() async {
    final query = _db.selectOnly(_db.habits)..addColumns([_db.habits.id]);
    final rows = await query.get();
    return {for (final row in rows) row.read(_db.habits.id)!};
  }

  /// Reads the snapshot, plans and writes in one transaction: habits first
  /// (the foreign key), then check-ins in the plan's order (deleted-final
  /// rows before live ones, for the partial unique index). Rows are upserted
  /// by id, never deleted. Any error rolls everything back.
  @override
  Future<BackupMergePlan> merge(BackupDocument document, DateTime now) =>
      _db.transaction(() async {
        final local = await _read();
        final plan = await _run(_planTask(local, document, now));
        if (plan.isEmpty) return plan;
        await _db.batch((batch) {
          batch
            ..insertAllOnConflictUpdate(
              _db.habits,
              plan.habitWrites.map(habitRowFromBackup).toList(),
            )
            ..insertAllOnConflictUpdate(
              _db.checkIns,
              plan.checkInWrites.map(checkInRowFromBackup).toList(),
            );
        });
        return plan;
      });
}
