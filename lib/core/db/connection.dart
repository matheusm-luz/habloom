import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Opens the on-device database file (`habloom.sqlite` in the app documents
/// directory, `app_flutter/` on Android). The Android backup rules include
/// this path.
QueryExecutor openAppDatabaseConnection() => driftDatabase(name: 'habloom');
