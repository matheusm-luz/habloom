import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:habloom/core/db/app_database.dart';

/// A fresh in-memory [AppDatabase]. Close it in `tearDown` or `addTearDown`.
AppDatabase createTestDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);
