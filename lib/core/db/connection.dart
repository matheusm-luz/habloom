import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Opens the on-device database file (`habloom.sqlite` in the app documents
/// directory, `app_flutter/` on Android). The Android backup rules include
/// this path.
///
/// The connection is shared across isolates: the reminder "Marcar como
/// feito" action writes from the notification plugin's background isolate,
/// and the app's `watch` streams must see it at once (spec 006, plan ›
/// Approach).
QueryExecutor openAppDatabaseConnection() => driftDatabase(
  name: 'habloom',
  native: const DriftNativeOptions(shareAcrossIsolates: true),
);
