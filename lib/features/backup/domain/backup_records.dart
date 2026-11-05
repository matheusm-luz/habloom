import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';

part 'backup_records.freezed.dart';

/// A full `habits` row as it travels in a backup file.
///
/// Unlike `Habit`, it keeps every stored column, [deletedAt] included, and
/// raw values where the app is lenient on read: [iconKey] stays a string so
/// an unknown key round-trips instead of becoming the default icon, and the
/// schedule stays as [scheduleType] (`daily` or `weekdays`) plus
/// [weekdaysMask] (Mon=1 ... Sun=64, 127 for daily). Timestamps are UTC
/// instants.
@freezed
abstract class BackupHabit with _$BackupHabit {
  const factory({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String name,
    required String iconKey,
    required String scheduleType,
    required int weekdaysMask,
    required LocalDate startDate,
    required int sortOrder,
    DateTime? deletedAt,
    DateTime? archivedAt,
    LocalTime? reminderTime,
  }) = _BackupHabit;

  const new _();

  /// Whether the row is a tombstone (soft-deleted).
  bool get isDeleted => deletedAt != null;
}

/// A full `check_ins` row as it travels in a backup file, [deletedAt]
/// included. Timestamps are UTC instants; [date] is the local date the habit
/// was done on.
@freezed
abstract class BackupCheckIn with _$BackupCheckIn {
  const factory({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String habitId,
    required LocalDate date,
    required DateTime completedAt,
    DateTime? deletedAt,
  }) = _BackupCheckIn;

  const new _();

  /// Whether the row is a tombstone (an un-checked day).
  bool get isDeleted => deletedAt != null;
}
