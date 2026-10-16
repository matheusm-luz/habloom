import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// The single local SQLite database.
///
/// Every schema change bumps [schemaVersion], adds a step to [migration] and
/// ships a migration test (see AGENTS.md, rule 8).
@DriftDatabase()
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy();
}
