import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Opens the on-device database file (`habloom.sqlite` in the app documents
/// directory, `app_flutter/` on Android). The Android backup rules include
/// this path; the journal mode stays SQLite's default (`delete`, not WAL),
/// so that one file holds every committed write when Auto Backup copies it
/// (test/android/backup_rules_test.dart checks both).
///
/// The connection is shared across isolates: the reminder "Marcar como
/// feito" action writes from the notification plugin's background isolate,
/// and the app's `watch` streams must see it at once (spec 006, plan ›
/// Approach).
///
/// [databasePath] and [tempDirectoryPath] replace the `path_provider`
/// directories, for tests only.
QueryExecutor openAppDatabaseConnection({
  Future<String> Function()? databasePath,
  Future<String?> Function()? tempDirectoryPath,
}) => driftDatabase(
  name: 'habloom',
  native: DriftNativeOptions(
    shareAcrossIsolates: true,
    databasePath: databasePath,
    tempDirectoryPath: tempDirectoryPath,
  ),
);
