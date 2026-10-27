import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';

import '../../helpers/habit_fixtures.dart';
import '../../helpers/test_database.dart';
import 'generated/default/generated/schema.dart';
import 'generated/default/generated/schema_v2.dart' as v2;

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    verifier = SchemaVerifier(GeneratedHelper());
  });

  Future<int> userVersion(AppDatabase db) async {
    final row = await db.customSelect('PRAGMA user_version').getSingle();
    return row.read<int>('user_version');
  }

  test('migrates from v1 to v3 and matches the v3 schema', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 3);
  });

  test('migrates from v2 to v3 and matches the v3 schema', () async {
    final schema = await verifier.schemaAt(2);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 3);
  });

  test('a v1 database opened by the v3 app has empty tables', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    await db.validateDatabaseSchema();
    expect(await db.select(db.habits).get(), isEmpty);
    expect(await db.select(db.checkIns).get(), isEmpty);
    expect(await userVersion(db), 3);
  });

  test('a v2 habit survives the upgrade, with no check-ins', () async {
    final schema = await verifier.schemaAt(2);
    final old = v2.DatabaseAtV2(schema.newConnection());
    await old
        .into(old.habits)
        .insert(
          const v2.HabitsData(
            id: 'h1',
            createdAt: 1000,
            updatedAt: 1000,
            name: 'Ler',
            iconKey: 'reading',
            scheduleType: 'daily',
            weekdaysMask: 127,
            startDate: '2026-10-01',
            sortOrder: 0,
          ),
        );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await db.validateDatabaseSchema();

    final habits = await db.select(db.habits).get();
    expect(habits.single.id, 'h1');
    expect(habits.single.name, 'Ler');
    expect(await db.select(db.checkIns).get(), isEmpty);
    expect(await userVersion(db), 3);
  });

  group('v3 check_ins constraints', () {
    late AppDatabase db;
    late String habitId;
    final date = LocalDate(2026, 10, 15);
    final instant = DateTime.utc(2026, 10, 15, 12);

    setUp(() async {
      db = createTestDatabase();
      habitId = (await seedHabit(db, name: 'Ler')).id;
    });
    tearDown(() => db.close());

    Future<void> insert(String id, {DateTime? deletedAt}) => db
        .into(db.checkIns)
        .insert(
          CheckInsCompanion.insert(
            id: id,
            createdAt: instant,
            updatedAt: instant,
            deletedAt: Value(deletedAt),
            habitId: habitId,
            date: date,
            completedAt: instant,
          ),
        );

    test('a second live row for (habit, date) is rejected', () async {
      await insert('c1');
      await expectLater(insert('c2'), throwsA(isA<SqliteException>()));
    });

    test('a live row next to a soft-deleted one is accepted', () async {
      await insert('c1', deletedAt: instant);
      await insert('c2');
      expect(await db.select(db.checkIns).get(), hasLength(2));
    });
  });
}
