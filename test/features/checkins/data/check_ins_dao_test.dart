import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/data/check_ins_dao.dart';

import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late CheckInsDao dao;
  late String habitId;
  final t0 = DateTime.utc(2026, 10, 15, 12);
  final date = LocalDate(2026, 10, 15);

  setUp(() async {
    db = createTestDatabase();
    dao = db.checkInsDao;
    habitId = (await seedHabit(db, name: 'Ler')).id;
  });
  tearDown(() => db.close());

  CheckInRow row(
    String id, {
    LocalDate? on,
    DateTime? deletedAt,
    String? habit,
  }) => CheckInRow(
    id: id,
    createdAt: t0,
    updatedAt: t0,
    deletedAt: deletedAt,
    habitId: habit ?? habitId,
    date: on ?? date,
    completedAt: t0,
  );

  test('watchLive excludes soft-deleted rows', () async {
    await dao.insertRow(row('a'));
    await dao.insertRow(row('b', on: date.minusDays(1)));
    await dao.insertRow(row('x', on: date.minusDays(2), deletedAt: t0));

    final rows = await dao.watchLive().first;
    expect(rows.map((r) => r.id), unorderedEquals(['a', 'b']));
  });

  test('watchLive emits again after each write', () async {
    final emissions = dao.watchLive().map((rows) => rows.length);
    final expectation = expectLater(emissions, emitsInOrder([0, 1, 0]));
    await pumpEventQueue();
    await dao.insertRow(row('a'));
    await pumpEventQueue();
    await dao.updateRow('a', CheckInsCompanion(deletedAt: Value(t0)));
    await expectation;
  });

  test('findLive returns the live row or null', () async {
    expect(await dao.findLive(habitId, date), isNull);
    await dao.insertRow(row('x', deletedAt: t0));
    expect(await dao.findLive(habitId, date), isNull);
    await dao.insertRow(row('a'));
    expect((await dao.findLive(habitId, date))?.id, 'a');
    expect(await dao.findLive(habitId, date.minusDays(1)), isNull);
  });

  test('findLatestDeleted returns the most recently deleted row', () async {
    expect(await dao.findLatestDeleted(habitId, date), isNull);
    await dao.insertRow(row('old', deletedAt: t0));
    await dao.insertRow(
      row('new', deletedAt: t0.add(const Duration(hours: 1))),
    );
    await dao.insertRow(row('live'));
    expect((await dao.findLatestDeleted(habitId, date))?.id, 'new');
  });

  test('an insert for an unknown habit fails (foreign keys on)', () async {
    await expectLater(
      dao.insertRow(row('a', habit: 'missing')),
      throwsA(isA<SqliteException>()),
    );
  });
}
