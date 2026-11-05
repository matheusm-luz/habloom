import 'package:drift/drift.dart';
import 'package:habloom/core/db/converters.dart';

/// The `app_settings` key/value table (see docs/architecture/data-model.md).
///
/// One row per [key]; [value] is JSON-encoded. Settings are device-local
/// and never exported. Timestamps are UTC epoch millis; [deletedAt] follows
/// the soft-delete convention and is unused for now.
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
  IntColumn get deletedAt =>
      integer().nullable().map(const UtcMillisConverter())();
  TextColumn get key => text().unique()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
