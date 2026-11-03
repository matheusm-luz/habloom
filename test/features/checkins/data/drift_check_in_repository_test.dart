import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/data/drift_check_in_repository.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late DriftCheckInRepository repository;
  late String habitId;
  final start = DateTime(2026, 10, 15, 9);
  final today = LocalDate(2026, 10, 15);

  setUp(() async {
    db = createTestDatabase();
    clock = FakeClock(start);
    repository = DriftCheckInRepository(
      db.checkInsDao,
      clock,
      UuidV7IdGenerator(),
    );
    habitId = (await seedHabit(db, name: 'Ler')).id;
  });
  tearDown(() => db.close());

  Future<List<CheckInRow>> rawRows() => db.select(db.checkIns).get();

  Future<String> rawDateText(String id) async {
    final row = await db
        .customSelect(
          'SELECT date FROM check_ins WHERE id = ?',
          variables: [Variable.withString(id)],
        )
        .getSingle();
    return row.read<String>('date');
  }

  void tick() => clock.advance(const Duration(minutes: 5));

  test('the first toggle checks: UUIDv7 id, timestamps, date text', () async {
    expect(await repository.toggle(habitId, today), isTrue);

    final row = (await rawRows()).single;
    expect(row.id, matches(RegExp('^[0-9a-f]{8}-[0-9a-f]{4}-7')));
    expect(row.habitId, habitId);
    expect(row.createdAt, row.updatedAt);
    expect(row.createdAt, start.toUtc());
    expect(row.completedAt, start.toUtc());
    expect(row.completedAt.isUtc, isTrue);
    expect(row.deletedAt, isNull);
    expect(await rawDateText(row.id), '2026-10-15');
  });

  test('the second toggle un-checks with a soft delete', () async {
    await repository.toggle(habitId, today);
    tick();
    expect(await repository.toggle(habitId, today), isFalse);

    final row = (await rawRows()).single;
    expect(row.deletedAt, clock.now().toUtc());
    expect(row.updatedAt, clock.now().toUtc());
  });

  test('the third toggle restores the same row', () async {
    await repository.toggle(habitId, today);
    final firstId = (await rawRows()).single.id;
    tick();
    await repository.toggle(habitId, today);
    tick();
    expect(await repository.toggle(habitId, today), isTrue);

    final row = (await rawRows()).single;
    expect(row.id, firstId);
    expect(row.deletedAt, isNull);
    expect(row.updatedAt, clock.now().toUtc());
    expect(row.updatedAt.isAfter(row.createdAt), isTrue);
    expect(row.completedAt, clock.now().toUtc());
  });

  test('toggles on two dates give two rows', () async {
    await repository.toggle(habitId, today);
    await repository.toggle(habitId, today.minusDays(1));
    expect(await rawRows(), hasLength(2));
    final dates = [
      for (final checkIn in await repository.watchAll().first) checkIn.date,
    ];
    expect(dates, unorderedEquals([today, today.minusDays(1)]));
  });

  test('watchAll emits after each toggle', () async {
    final counts = repository.watchAll().map((list) => list.length);
    final expectation = expectLater(counts, emitsInOrder([0, 1, 0, 1]));
    await pumpEventQueue();
    for (var i = 0; i < 3; i++) {
      await repository.toggle(habitId, today);
      await pumpEventQueue();
    }
    await expectation;
  });

  group('markDone', () {
    test('with no row inserts one and returns true', () async {
      expect(await repository.markDone(habitId, today), isTrue);
      final row = (await rawRows()).single;
      expect(row.date, today);
      expect(row.deletedAt, isNull);
      expect(row.completedAt, start.toUtc());
    });

    test('with a live row writes nothing and returns false', () async {
      await repository.toggle(habitId, today);
      final before = (await rawRows()).single;
      tick();

      expect(await repository.markDone(habitId, today), isFalse);
      final after = (await rawRows()).single;
      expect(after, before);
    });

    test('after an undo restores the same row and returns true', () async {
      await repository.toggle(habitId, today);
      tick();
      await repository.toggle(habitId, today);
      final undone = (await rawRows()).single;
      expect(undone.deletedAt, isNotNull);
      tick();

      expect(await repository.markDone(habitId, today), isTrue);
      final restored = (await rawRows()).single;
      expect(restored.id, undone.id);
      expect(restored.deletedAt, isNull);
      expect(restored.updatedAt, clock.now().toUtc());
    });

    test('twice leaves exactly one live row', () async {
      expect(await repository.markDone(habitId, today), isTrue);
      expect(await repository.markDone(habitId, today), isFalse);
      final rows = await rawRows();
      expect(rows, hasLength(1));
      expect(rows.single.deletedAt, isNull);
    });

    test('concurrent calls leave exactly one live row', () async {
      final results = await Future.wait([
        repository.markDone(habitId, today),
        repository.markDone(habitId, today),
      ]);
      expect(results.where((changed) => changed), hasLength(1));
      expect(await rawRows(), hasLength(1));
    });
  });
}
