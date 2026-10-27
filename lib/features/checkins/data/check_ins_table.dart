import 'package:drift/drift.dart';
import 'package:habloom/core/db/converters.dart';
// A check-in belongs to a habit; the foreign key is the one link between the
// two features' tables.
import 'package:habloom/features/habits/data/habits_table.dart';

/// The `check_ins` table (see docs/architecture/data-model.md).
///
/// Timestamps are UTC epoch millis; `date` is the local `yyyy-MM-dd` date the
/// habit was done on. Un-checking soft-deletes the row; the partial unique
/// index allows at most one live row per (habit, date).
@DataClassName('CheckInRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX check_ins_live_habit_date '
  'ON check_ins (habit_id, date) WHERE deleted_at IS NULL',
)
class CheckIns extends Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
  IntColumn get deletedAt =>
      integer().nullable().map(const UtcMillisConverter())();
  TextColumn get habitId => text().references(Habits, #id)();
  TextColumn get date => text().map(const LocalDateConverter())();
  IntColumn get completedAt => integer().map(const UtcMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
