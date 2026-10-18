import 'package:drift/drift.dart';
import 'package:habloom/core/db/app_database.steps.dart';
import 'package:habloom/core/db/converters.dart';
import 'package:habloom/core/time/local_date.dart';
// `core/db` is the one place allowed to import every feature's `data/`
// tables, because Drift needs a single database class.
import 'package:habloom/features/habits/data/habits_dao.dart';
import 'package:habloom/features/habits/data/habits_table.dart';

part 'app_database.g.dart';

/// The single local SQLite database.
///
/// Every schema change bumps [schemaVersion], adds a step to [migration] and
/// ships a migration test (see AGENTS.md, rule 8). After a change, run
/// `dart run drift_dev make-migrations` to dump the schema and regenerate
/// `app_database.steps.dart`.
@DriftDatabase(tables: [Habits], daos: [HabitsDao])
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) => m.createTable(schema.habits),
    ),
  );
}
