// The CHECK on weekdays_mask reads its own column getter, a Drift idiom.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';
import 'package:habloom/core/db/converters.dart';

/// The `habits` table (see docs/architecture/data-model.md).
///
/// Timestamps are UTC epoch millis. `schedule_type` is `daily` or `weekdays`;
/// `weekdays_mask` is Mon=1 ... Sun=64, 127 for daily.
@DataClassName('HabitRow')
class Habits extends Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
  IntColumn get deletedAt =>
      integer().nullable().map(const UtcMillisConverter())();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get iconKey => text()();
  TextColumn get scheduleType => text()();
  IntColumn get weekdaysMask =>
      integer().check(weekdaysMask.isBetweenValues(1, 127))();
  TextColumn get startDate => text().map(const LocalDateConverter())();
  IntColumn get sortOrder => integer()();
  IntColumn get archivedAt =>
      integer().nullable().map(const UtcMillisConverter())();

  /// Local wall-clock reminder time `HH:mm`; `NULL` means no reminder.
  TextColumn get reminderTime =>
      text().nullable().map(const LocalTimeConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
