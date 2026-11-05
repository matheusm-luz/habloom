import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_merge.dart';

/// Full-row access to the local habits and check-ins, tombstones included.
abstract interface class BackupStore {
  /// Every habit and check-in row, read as one consistent snapshot.
  Future<BackupSnapshot> snapshot();

  /// The id of every local habit, soft-deleted ones included.
  Future<Set<String>> habitIds();

  /// Merges [document] into the database in one transaction (see
  /// [planMerge]), with [now] as the stamp for rows the merge itself changes,
  /// and returns the plan that was applied. On any error nothing is written.
  Future<BackupMergePlan> merge(BackupDocument document, DateTime now);
}
