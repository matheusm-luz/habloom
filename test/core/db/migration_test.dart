import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';

import '../../helpers/habit_fixtures.dart';
import '../../helpers/test_database.dart';
import 'generated/default/generated/schema.dart';
import 'generated/default/generated/schema_v2.dart' as v2;
import 'generated/default/generated/schema_v3.dart' as v3;
import 'generated/default/generated/schema_v4.dart' as v4;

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

  for (final from in [1, 2, 3, 4]) {
    test('migrates from v$from to v5 and matches the v5 schema', () async {
      final schema = await verifier.schemaAt(from);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, 5);
    });
  }

  test('a v1 database opened by the v5 app has empty tables', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    await db.validateDatabaseSchema();
    expect(await db.select(db.habits).get(), isEmpty);
    expect(await db.select(db.checkIns).get(), isEmpty);
    expect(await db.select(db.appSettings).get(), isEmpty);
    expect(await userVersion(db), 5);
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
    expect(await userVersion(db), 5);
  });

  test('a v3 habit survives the upgrade with no reminder', () async {
    final schema = await verifier.schemaAt(3);
    final old = v3.DatabaseAtV3(schema.newConnection());
    await old
        .into(old.habits)
        .insert(
          const v3.HabitsData(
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

    final raw = await db
        .customSelect(
          'SELECT reminder_time FROM habits WHERE id = ?',
          variables: [Variable.withString('h1')],
        )
        .getSingle();
    expect(raw.read<String?>('reminder_time'), isNull);
    final habits = await db.select(db.habits).get();
    expect(habits.single.name, 'Ler');
    expect(habits.single.reminderTime, isNull);
    expect(await userVersion(db), 5);
  });

  test('a v4 habit with a reminder and its check-ins survive', () async {
    final schema = await verifier.schemaAt(4);
    final old = v4.DatabaseAtV4(schema.newConnection());
    await old
        .into(old.habits)
        .insert(
          const v4.HabitsData(
            id: 'h1',
            createdAt: 1000,
            updatedAt: 1000,
            name: 'Ler',
            iconKey: 'reading',
            scheduleType: 'weekdays',
            weekdaysMask: 21,
            startDate: '2026-10-01',
            sortOrder: 0,
            reminderTime: '07:30',
          ),
        );
    for (final (id, deletedAt) in [('c1', null), ('c2', 3000)]) {
      await old
          .into(old.checkIns)
          .insert(
            v4.CheckInsData(
              id: id,
              createdAt: 2000,
              updatedAt: deletedAt ?? 2000,
              deletedAt: deletedAt,
              habitId: 'h1',
              date: id == 'c1' ? '2026-10-14' : '2026-10-15',
              completedAt: 2000,
            ),
          );
    }
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await db.validateDatabaseSchema();

    final habit = (await db.select(db.habits).get()).single;
    expect(habit.reminderTime, const LocalTime(7, 30));
    expect(habit.weekdaysMask, 21);
    final checkIns = await (db.select(
      db.checkIns,
    )..orderBy([(c) => OrderingTerm.asc(c.id)])).get();
    expect(checkIns.map((c) => c.id), ['c1', 'c2']);
    expect(checkIns.first.date, LocalDate(2026, 10, 14));
    expect(checkIns.first.deletedAt, isNull);
    expect(
      checkIns.last.deletedAt,
      DateTime.fromMillisecondsSinceEpoch(3000, isUtc: true),
    );
    expect(await db.select(db.appSettings).get(), isEmpty);
    expect(await userVersion(db), 5);
  });

  group('check_ins constraints', () {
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
