import 'dart:isolate';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/backup/data/backup_row_mapper.dart';
import 'package:habloom/features/backup/data/drift_backup_store.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_records.dart';

import '../../../helpers/backup_fixtures.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftBackupStore store;
  final now = DateTime.utc(2026, 11, 3, 12);
  final removed = DateTime.utc(2026, 10, 20, 11);

  setUp(() {
    db = createTestDatabase();
    store = DriftBackupStore(db);
  });
  tearDown(() => db.close());

  Future<void> seed({
    List<BackupHabit> habits = const [],
    List<BackupCheckIn> checkIns = const [],
  }) async {
    for (final habit in habits) {
      await db.into(db.habits).insert(habitRowFromBackup(habit));
    }
    for (final checkIn in checkIns) {
      await db.into(db.checkIns).insert(checkInRowFromBackup(checkIn));
    }
  }

  Future<List<HabitRow>> habitRows() =>
      (db.select(db.habits)..orderBy([(h) => OrderingTerm.asc(h.id)])).get();

  Future<List<CheckInRow>> checkInRows() =>
      (db.select(db.checkIns)..orderBy([(c) => OrderingTerm.asc(c.id)])).get();

  /// A local state with a tombstone of each kind and a live day that collides
  /// with the sample's `check-1-14`.
  Future<void> seedLocal() => seed(
    habits: [
      backupHabit(id: 'habit-1', name: 'Ler local'),
      backupHabit(id: 'local-a', sortOrder: 1),
      backupHabit(
        id: 'local-dead',
        sortOrder: 2,
        deletedAt: removed,
        updatedAt: removed,
      ),
    ],
    checkIns: [
      backupCheckIn(
        id: 'local-live',
        habitId: 'habit-1',
        date: LocalDate(2026, 10, 14),
      ),
      backupCheckIn(
        id: 'local-gone',
        habitId: 'local-a',
        date: LocalDate(2026, 10, 14),
        deletedAt: removed,
        updatedAt: removed,
      ),
    ],
  );

  group('reads', () {
    test('snapshot returns every row, tombstones included', () async {
      final sample = sampleBackupDocument();
      await seed(habits: sample.habits, checkIns: sample.checkIns);

      final snapshot = await store.snapshot();

      expect(snapshot.habits, unorderedEquals(sample.habits));
      expect(snapshot.checkIns, unorderedEquals(sample.checkIns));
    });

    test('snapshot of an empty database is empty', () async {
      final snapshot = await store.snapshot();

      expect(snapshot.habits, isEmpty);
      expect(snapshot.checkIns, isEmpty);
    });

    test('habitIds includes soft-deleted habits', () async {
      await seedLocal();

      expect(await store.habitIds(), {'habit-1', 'local-a', 'local-dead'});
    });
  });

  group('merge', () {
    test('into an empty database every row equals the file', () async {
      final sample = sampleBackupDocument();

      final plan = await store.merge(sample, now);
      final snapshot = await store.snapshot();

      expect(snapshot.habits, unorderedEquals(sample.habits));
      expect(snapshot.checkIns, unorderedEquals(sample.checkIns));
      expect(plan.habitsChanged, 5);
      expect(plan.checkInsChanged, 122);
    });

    test('into a seeded database nothing is lost and one live row per day '
        'remains', () async {
      await seedLocal();
      final before = await store.snapshot();

      final plan = await store.merge(sampleBackupDocument(), now);
      final habits = await habitRows();
      final checkIns = await checkInRows();

      // Never fewer rows; every local id still present.
      expect(habits.length, greaterThanOrEqualTo(before.habits.length));
      expect(checkIns.length, greaterThanOrEqualTo(before.checkIns.length));
      expect(
        habits.map((h) => h.id),
        containsAll(before.habits.map((h) => h.id)),
      );
      expect(
        checkIns.map((c) => c.id),
        containsAll(before.checkIns.map((c) => c.id)),
      );

      // The collision on habit-1 / 2026-10-14 left exactly one live row.
      final live = checkIns.where(
        (c) =>
            c.habitId == 'habit-1' &&
            c.date == LocalDate(2026, 10, 14) &&
            c.deletedAt == null,
      );
      expect(live, hasLength(1));

      // Habit order over non-deleted habits is 0..n-1.
      final orders =
          habits
              .where((h) => h.deletedAt == null)
              .map((h) => h.sortOrder)
              .toList()
            ..sort();
      expect(orders, List.generate(orders.length, (i) => i));

      // The returned counts match what was written.
      expect(plan.habitWrites.length, greaterThanOrEqualTo(plan.habitsChanged));
      expect(plan.checkInsChanged, plan.checkInWrites.length);
      final after = await store.snapshot();
      for (final written in plan.habitWrites) {
        expect(after.habits, contains(written));
      }
      for (final written in plan.checkInWrites) {
        expect(after.checkIns, contains(written));
      }
    });

    test('a second merge of the same file writes nothing', () async {
      await seedLocal();
      await store.merge(sampleBackupDocument(), now);
      final before = await store.snapshot();

      final plan = await store.merge(
        sampleBackupDocument(),
        now.add(const Duration(hours: 1)),
      );

      expect(plan.isEmpty, isTrue);
      final after = await store.snapshot();
      expect(after.habits, unorderedEquals(before.habits));
      expect(after.checkIns, unorderedEquals(before.checkIns));
    });

    test(
      'a check-in for a habit only in the file is written after its habit',
      () async {
        final document = BackupDocument(
          exportedAt: now,
          habits: [backupHabit(id: 'new-habit')],
          checkIns: [
            backupCheckIn(
              id: 'new-check',
              habitId: 'new-habit',
              date: LocalDate(2026, 10, 2),
            ),
          ],
        );

        await store.merge(document, now);

        expect((await checkInRows()).single.habitId, 'new-habit');
      },
    );

    test('plans on a real isolate when given Isolate.run', () async {
      await seedLocal();
      final isolated = DriftBackupStore(db, run: Isolate.run);

      final plan = await isolated.merge(sampleBackupDocument(), now);

      expect(plan.checkInsChanged, greaterThan(0));
      expect(
        (await isolated.merge(sampleBackupDocument(), now)).isEmpty,
        isTrue,
      );
    });

    test('a failure midway rolls everything back (AC13)', () async {
      await seedLocal();
      final habitsBefore = await habitRows();
      final checkInsBefore = await checkInRows();
      await db.customStatement(
        'CREATE TEMP TRIGGER fail_one_insert BEFORE INSERT ON check_ins '
        "WHEN NEW.id = 'check-2-5' "
        "BEGIN SELECT RAISE(ABORT, 'injected failure'); END",
      );

      await expectLater(
        store.merge(sampleBackupDocument(), now),
        throwsA(anything),
      );

      expect(await habitRows(), habitsBefore);
      expect(await checkInRows(), checkInsBefore);
    });
  });
}
