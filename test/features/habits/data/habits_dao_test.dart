import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/data/habits_dao.dart';

import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late HabitsDao dao;
  final t0 = DateTime.utc(2026, 10, 15, 12);

  setUp(() {
    db = createTestDatabase();
    dao = db.habitsDao;
  });
  tearDown(() => db.close());

  HabitRow row(String id, {required int sortOrder, DateTime? deletedAt}) =>
      HabitRow(
        id: id,
        createdAt: t0,
        updatedAt: t0,
        deletedAt: deletedAt,
        name: id,
        iconKey: 'walk',
        scheduleType: 'daily',
        weekdaysMask: 127,
        startDate: LocalDate(2026, 10, 15),
        sortOrder: sortOrder,
      );

  test('watchAll excludes deleted rows and orders by sort_order', () async {
    await dao.insertHabit(row('c', sortOrder: 2));
    await dao.insertHabit(row('a', sortOrder: 0));
    await dao.insertHabit(row('x', sortOrder: 1, deletedAt: t0));
    await dao.insertHabit(row('b', sortOrder: 1));

    final rows = await dao.watchAll().first;
    expect(rows.map((r) => r.id), ['a', 'b', 'c']);
  });

  test('watchAll emits again after a write', () async {
    final emissions = dao.watchAll().map((rows) => rows.length);
    final expectation = expectLater(emissions, emitsInOrder([0, 1]));
    await pumpEventQueue();
    await dao.insertHabit(row('a', sortOrder: 0));
    await expectation;
  });

  test('watchById emits the row, and null once it is deleted', () async {
    await dao.insertHabit(row('a', sortOrder: 0));
    expect((await dao.watchById('a').first)?.id, 'a');
    expect(await dao.watchById('missing').first, isNull);

    await dao.updateHabit('a', HabitsCompanion(deletedAt: Value(t0)));
    expect(await dao.watchById('a').first, isNull);
  });

  test('maxSortOrder is null on an empty table', () async {
    expect(await dao.maxSortOrder(), isNull);
  });

  test('maxSortOrder ignores deleted rows', () async {
    await dao.insertHabit(row('a', sortOrder: 0));
    await dao.insertHabit(row('b', sortOrder: 4));
    await dao.insertHabit(row('x', sortOrder: 9, deletedAt: t0));
    expect(await dao.maxSortOrder(), 4);
  });

  group('hasAnyRow', () {
    test('is false on an empty table', () async {
      expect(await dao.hasAnyRow(), isFalse);
    });

    test('is true with an active row', () async {
      await dao.insertHabit(row('a', sortOrder: 0));
      expect(await dao.hasAnyRow(), isTrue);
    });

    test('is true with only an archived row', () async {
      await dao.insertHabit(
        row('a', sortOrder: 0).copyWith(archivedAt: Value(t0)),
      );
      expect(await dao.hasAnyRow(), isTrue);
    });

    test('counts soft-deleted rows', () async {
      await dao.insertHabit(row('x', sortOrder: 0, deletedAt: t0));
      expect(await dao.hasAnyRow(), isTrue);
    });
  });

  test('updateHabit does not touch deleted rows', () async {
    await dao.insertHabit(row('x', sortOrder: 0, deletedAt: t0));
    final count = await dao.updateHabit(
      'x',
      const HabitsCompanion(name: Value('renamed')),
    );
    expect(count, 0);
  });

  test('setSortOrders writes index as sort_order in one transaction', () async {
    await dao.insertHabit(row('a', sortOrder: 0));
    await dao.insertHabit(row('b', sortOrder: 1));
    await dao.insertHabit(row('c', sortOrder: 2));
    final t1 = t0.add(const Duration(minutes: 1));

    final emissions = <List<String>>[];
    final sub = dao.watchAll().listen(
      (rows) => emissions.add([for (final r in rows) r.id]),
    );
    await pumpEventQueue();

    await dao.setSortOrders(['c', 'a', 'b'], updatedAt: t1);
    await pumpEventQueue();
    await sub.cancel();

    final rows = await dao.watchAll().first;
    expect(rows.map((r) => r.id), ['c', 'a', 'b']);
    expect(rows.map((r) => r.sortOrder), [0, 1, 2]);
    expect(rows.every((r) => r.updatedAt == t1), isTrue);
    // A single transaction notifies listeners once, never a half-written order.
    expect(emissions, [
      ['a', 'b', 'c'],
      ['c', 'a', 'b'],
    ]);
  });
}
