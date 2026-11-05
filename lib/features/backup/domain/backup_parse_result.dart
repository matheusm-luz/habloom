import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:meta/meta.dart';

/// Why a file could not be read as a backup. Each one has its own message.
enum BackupParseError {
  /// Not JSON, not an object, or its `format` is not `habloom-backup`.
  notABackup,

  /// A Habloom backup with a `version` newer than this app reads.
  newerVersion,

  /// A Habloom backup whose envelope or one of whose records is invalid.
  corrupt,
}

/// The result of reading a backup file: a document or an error.
@immutable
sealed class BackupParseResult {
  const new();
}

/// The file is a valid backup holding [document].
final class BackupParsed extends BackupParseResult {
  const new(this.document);

  final BackupDocument document;

  @override
  bool operator ==(Object other) =>
      other is BackupParsed && other.document == document;

  @override
  int get hashCode => document.hashCode;

  @override
  String toString() => 'BackupParsed(${document.liveHabitCount} habits)';
}

/// The file was rejected with [error]; nothing in it may be imported.
final class BackupRejected extends BackupParseResult {
  const new(this.error);

  final BackupParseError error;

  @override
  bool operator ==(Object other) =>
      other is BackupRejected && other.error == error;

  @override
  int get hashCode => error.hashCode;

  @override
  String toString() => 'BackupRejected(${error.name})';
}
