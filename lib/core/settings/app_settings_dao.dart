import 'package:drift/drift.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/settings/app_settings_table.dart';

part 'app_settings_dao.g.dart';

/// Queries on the `app_settings` table. Reads leave out soft-deleted rows.
@DriftAccessor(tables: [AppSettings])
class AppSettingsDao extends DatabaseAccessor<AppDatabase>
    with _$AppSettingsDaoMixin {
  new(super.attachedDatabase);

  SimpleSelectStatement<$AppSettingsTable, AppSettingRow> _byKey(String key) =>
      select(appSettings)
        ..where((s) => s.key.equals(key) & s.deletedAt.isNull());

  /// The value stored under [key], emitted again on every change.
  Stream<String?> watchValue(String key) =>
      _byKey(key).watchSingleOrNull().map((row) => row?.value);

  /// The value stored under [key], or `null`, read once.
  Future<String?> getValue(String key) async =>
      (await _byKey(key).getSingleOrNull())?.value;

  /// Stores [value] under [key]. An existing row keeps its `id` and
  /// `createdAt` and gets [now] as `updatedAt`; a new row gets [newId].
  Future<void> upsert({
    required String key,
    required String value,
    required DateTime now,
    required String Function() newId,
  }) => transaction(() async {
    final existing = await (select(
      appSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    if (existing == null) {
      await into(appSettings).insert(
        AppSettingsCompanion.insert(
          id: newId(),
          createdAt: now,
          updatedAt: now,
          key: key,
          value: value,
        ),
      );
      return;
    }
    await (update(appSettings)..where((s) => s.id.equals(existing.id))).write(
      AppSettingsCompanion(
        value: Value(value),
        updatedAt: Value(now),
        deletedAt: const Value(null),
      ),
    );
  });
}
