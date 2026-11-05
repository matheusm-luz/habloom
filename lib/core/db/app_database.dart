import 'package:drift/drift.dart';
import 'package:habloom/core/db/app_database.steps.dart';
import 'package:habloom/core/db/converters.dart';
import 'package:habloom/core/settings/app_settings_dao.dart';
import 'package:habloom/core/settings/app_settings_table.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
// `core/db` is the one place allowed to import every feature's `data/`
// tables, because Drift needs a single database class.
import 'package:habloom/features/checkins/data/check_ins_dao.dart';
import 'package:habloom/features/checkins/data/check_ins_table.dart';
import 'package:habloom/features/habits/data/habits_dao.dart';
import 'package:habloom/features/habits/data/habits_table.dart';

part 'app_database.g.dart';

/// The single local SQLite database.
///
/// Every schema change bumps [schemaVersion], adds a step to [migration] and
/// ships a migration test (see AGENTS.md, rule 8). After a change, run
/// `dart run drift_dev make-migrations` to dump the schema and regenerate
/// `app_database.steps.dart`.
@DriftDatabase(
  tables: [Habits, CheckIns, AppSettings],
  daos: [HabitsDao, CheckInsDao, AppSettingsDao],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) => m.createTable(schema.habits),
      from2To3: (m, schema) async {
        await m.createTable(schema.checkIns);
        await m.createIndex(schema.checkInsLiveHabitDate);
      },
      from3To4: (m, schema) =>
          m.addColumn(schema.habits, schema.habits.reminderTime),
      from4To5: (m, schema) => m.createTable(schema.appSettings),
    ),
    // SQLite leaves foreign keys off by default; check_ins.habit_id needs it.
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
