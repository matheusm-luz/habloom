import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/backup/domain/backup_records.dart';

part 'backup_document.freezed.dart';

/// Everything a backup file holds: every habit and check-in row, tombstones
/// included, and the UTC instant [exportedAt] it was written at.
///
/// The file's `format` and `version` are not fields: a document in memory is
/// always the [currentVersion] of the [formatId] format.
@freezed
abstract class BackupDocument with _$BackupDocument {
  const factory({
    required DateTime exportedAt,
    required List<BackupHabit> habits,
    required List<BackupCheckIn> checkIns,
  }) = _BackupDocument;

  const new _();

  /// The value of the file's `format` field.
  static const String formatId = 'habloom-backup';

  /// The newest file `version` this app writes and reads.
  static const int currentVersion = 1;

  /// The suggested file name for an export on the local [date].
  static String fileNameFor(LocalDate date) =>
      'habloom-backup-${date.toIsoString()}.json';

  /// Habits that are not deleted (archived ones count).
  int get liveHabitCount => habits.where((h) => !h.isDeleted).length;

  /// Check-ins that are not deleted.
  int get liveCheckInCount => checkIns.where((c) => !c.isDeleted).length;
}
