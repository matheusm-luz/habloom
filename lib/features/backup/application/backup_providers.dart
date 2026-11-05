import 'dart:convert';
import 'dart:isolate';

import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/settings/app_settings_providers.dart';
import 'package:habloom/features/backup/data/drift_backup_store.dart';
import 'package:habloom/features/backup/data/file_picker_backup_files.dart';
import 'package:habloom/features/backup/domain/background_runner.dart';
import 'package:habloom/features/backup/domain/backup_files.dart';
import 'package:habloom/features/backup/domain/backup_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'backup_providers.g.dart';

/// The `app_settings` key of the last successful export instant. Device
/// local: it is never exported.
const String lastExportSettingKey = 'backup.lastExportAt';

/// Where encoding, parsing and merge planning run: another isolate, so a
/// multi-megabyte backup never blocks the UI. Tests run them inline.
@Riverpod(keepAlive: true)
BackgroundRunner backupRunner(Ref ref) => Isolate.run;

/// Full-row access to habits and check-ins for export and import.
@Riverpod(keepAlive: true)
BackupStore backupStore(Ref ref) => DriftBackupStore(
  ref.watch(appDatabaseProvider),
  run: ref.watch(backupRunnerProvider),
);

/// The system file pickers. Tests override it with a `FakeBackupFiles`.
@Riverpod(keepAlive: true)
BackupFiles backupFiles(Ref ref) => const FilePickerBackupFiles();

/// The instant of the last successful export (UTC), or `null` before any
/// export or if the stored value is malformed.
@riverpod
Stream<DateTime?> lastExport(Ref ref) => ref
    .watch(appSettingsStoreProvider)
    .watch(lastExportSettingKey)
    .map(decodeLastExport);

/// [instant] as the JSON string stored under [lastExportSettingKey].
String encodeLastExport(DateTime instant) =>
    jsonEncode(instant.toUtc().toIso8601String());

/// The instant stored as [value], or `null` if it is missing or malformed.
DateTime? decodeLastExport(String? value) {
  if (value == null) return null;
  try {
    final decoded = jsonDecode(value);
    return decoded is String ? DateTime.tryParse(decoded)?.toUtc() : null;
  } on FormatException {
    return null;
  }
}
