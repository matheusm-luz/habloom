import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:habloom/core/db/app_database.dart';

/// A fresh in-memory [AppDatabase]. Close it in `tearDown` or `addTearDown`.
AppDatabase createTestDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// An [AppDatabase] stored in [file], for tests that close and reopen the
/// database (an app restart). Close it before opening [file] again.
AppDatabase createFileTestDatabase(File file) => AppDatabase(
  DatabaseConnection(NativeDatabase(file), closeStreamsSynchronously: true),
);
