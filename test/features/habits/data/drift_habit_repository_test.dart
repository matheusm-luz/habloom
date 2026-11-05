import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/data/drift_habit_repository.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late DriftHabitRepository repository;
  final start = DateTime(2026, 10, 15, 9);
  final today = LocalDate(2026, 10, 15);

  setUp(() {
    db = createTestDatabase();
    clock = FakeClock(start);
    repository = DriftHabitRepository(db.habitsDao, clock, UuidV7IdGenerator());
  });
  tearDown(() => db.close());

  Future<Habit> create(String name, {Schedule? schedule}) => repository.create(
    name: name,
    icon: HabitIcon.reading,
    schedule: schedule ?? const DailySchedule(),
    startDate: today,
  );

  Future<HabitRow> rawRow(String id) =>
      (db.select(db.habits)..where((h) => h.id.equals(id))).getSingle();

  Future<List<String>> watchedIds() async => [
    for (final habit in await repository.watchAll().first) habit.id,
  ];

  void tick() => clock.advance(const Duration(minutes: 5));

  group('hasAnyRow', () {
    test('is false without habits', () async {
      expect(await repository.hasAnyRow(), isFalse);
    });

    test('is true with an active habit', () async {
      await create('Ler');
      expect(await repository.hasAnyRow(), isTrue);
    });

    test('is true with only an archived habit', () async {
      final habit = await create('Ler');
      await repository.archive(habit.id);
      expect(await repository.hasAnyRow(), isTrue);
    });

    test('is true with only a soft-deleted habit', () async {
      final habit = await create('Ler');
      await repository.softDelete(habit.id);
      expect(await repository.hasAnyRow(), isTrue);
    });
  });

  group('create', () {
    test('gives a UUIDv7 id and matching timestamps', () async {
      final habit = await create('Ler');

      expect(habit.id, matches(RegExp('^[0-9a-f]{8}-[0-9a-f]{4}-7')));
      final row = await rawRow(habit.id);
      expect(row.createdAt, start.toUtc());
      expect(row.updatedAt, row.createdAt);
      expect(row.deletedAt, isNull);
      expect(row.archivedAt, isNull);
      expect(row.startDate, today);
      expect(row.name, 'Ler');
      expect(row.iconKey, 'reading');
    });

    test('places habits after the existing ones', () async {
      final a = await create('A');
      final b = await create('B');
      final c = await create('C');
      expect([a.sortOrder, b.sortOrder, c.sortOrder], [0, 1, 2]);
    });

    test('counts archived habits but not deleted ones in the order', () async {
      final a = await create('A');
      final b = await create('B');
      await repository.archive(a.id);
      await repository.softDelete(b.id);
      final c = await create('C');
      expect(c.sortOrder, 1);
    });

    test('rejects a 61-character name', () async {
      await expectLater(create('a' * 61), throwsArgumentError);
      expect(await watchedIds(), isEmpty);
    });

    test('rejects a blank or untrimmed name', () async {
      await expectLater(create('   '), throwsArgumentError);
      await expectLater(create(' Ler '), throwsArgumentError);
    });
  });

  group('update', () {
    test('changes name, icon and schedule and advances updated_at', () async {
      final habit = await create('Ler');
      tick();
      await repository.update(
        habit.id,
        name: 'Ler 10 páginas',
        icon: HabitIcon.study,
        schedule: Schedule.fromWeekdays(const {1, 3, 5}),
        reminderTime: null,
      );

      final row = await rawRow(habit.id);
      expect(row.name, 'Ler 10 páginas');
      expect(row.iconKey, 'study');
      expect(row.scheduleType, 'weekdays');
      expect(row.weekdaysMask, 21);
      expect(row.updatedAt, clock.now().toUtc());
      expect(row.updatedAt.isAfter(row.createdAt), isTrue);
    });

    test('keeps start date, created_at and sort order', () async {
      await create('First');
      final habit = await create('Ler');
      clock.advance(const Duration(days: 3));
      await repository.update(
        habit.id,
        name: 'Correr',
        icon: HabitIcon.workout,
        schedule: const DailySchedule(),
        reminderTime: null,
      );

      final row = await rawRow(habit.id);
      expect(row.startDate, today);
      expect(row.createdAt, start.toUtc());
      expect(row.sortOrder, 1);
    });

    test('rejects an invalid name', () async {
      final habit = await create('Ler');
      await expectLater(
        repository.update(
          habit.id,
          name: '',
          icon: HabitIcon.walk,
          schedule: const DailySchedule(),
          reminderTime: null,
        ),
        throwsArgumentError,
      );
    });
  });

  group('reminderTime', () {
    Future<String?> rawReminder(String id) async {
      final row = await db
          .customSelect(
            'SELECT reminder_time FROM habits WHERE id = ?',
            variables: [Variable.withString(id)],
          )
          .getSingle();
      return row.read<String?>('reminder_time');
    }

    test('create without a reminder stores NULL', () async {
      final habit = await create('Ler');
      expect(habit.reminderTime, isNull);
      expect(await rawReminder(habit.id), isNull);
    });

    test('create with a reminder stores HH:mm', () async {
      final habit = await repository.create(
        name: 'Ler',
        icon: HabitIcon.reading,
        schedule: const DailySchedule(),
        startDate: today,
        reminderTime: const LocalTime(7, 30),
      );
      expect(habit.reminderTime, const LocalTime(7, 30));
      expect(await rawReminder(habit.id), '07:30');
      expect(
        (await repository.getById(habit.id))!.reminderTime,
        const LocalTime(7, 30),
      );
    });

    test('update sets and clears it and advances updated_at', () async {
      final habit = await create('Ler');
      tick();
      await repository.update(
        habit.id,
        name: 'Ler',
        icon: HabitIcon.reading,
        schedule: const DailySchedule(),
        reminderTime: const LocalTime(21, 0),
      );
      expect(await rawReminder(habit.id), '21:00');

      tick();
      await repository.update(
        habit.id,
        name: 'Ler',
        icon: HabitIcon.reading,
        schedule: const DailySchedule(),
        reminderTime: null,
      );
      expect(await rawReminder(habit.id), isNull);
      expect((await rawRow(habit.id)).updatedAt, clock.now().toUtc());
    });
  });

  group('watch', () {
    test('watchAll emits after each write', () async {
      final emissions = <List<String>>[];
      final sub = repository.watchAll().listen(
        (habits) => emissions.add([for (final h in habits) h.name]),
      );
      addTearDown(sub.cancel);
      await pumpEventQueue();

      final habit = await create('A');
      await pumpEventQueue();
      await repository.update(
        habit.id,
        name: 'B',
        icon: HabitIcon.walk,
        schedule: const DailySchedule(),
        reminderTime: null,
      );
      await pumpEventQueue();

      expect(emissions, [
        <String>[],
        ['A'],
        ['B'],
      ]);
    });

    test('watchById emits the habit with domain values', () async {
      final habit = await create(
        'Ler',
        schedule: Schedule.fromWeekdays(const {2}),
      );
      expect(await repository.watchById(habit.id).first, habit);
    });
  });

  group('archive and restore', () {
    test('archive sets archived_at and updated_at only', () async {
      await create('First');
      final habit = await create('Ler');
      tick();
      await repository.archive(habit.id);

      final row = await rawRow(habit.id);
      expect(row.archivedAt, clock.now().toUtc());
      expect(row.updatedAt, clock.now().toUtc());
      expect(row.startDate, today);
      expect(row.sortOrder, 1);
      final watched = await repository.watchById(habit.id).first;
      expect(watched?.isArchived, isTrue);
    });

    test('restore clears archived_at, keeping start date and order', () async {
      await create('First');
      final habit = await create('Ler');
      tick();
      await repository.archive(habit.id);
      clock.advance(const Duration(days: 10));
      await repository.restore(habit.id);

      final row = await rawRow(habit.id);
      expect(row.archivedAt, isNull);
      expect(row.updatedAt, clock.now().toUtc());
      expect(row.startDate, today);
      expect(row.sortOrder, 1);
    });
  });

  group('softDelete', () {
    test('keeps the row with deleted_at set', () async {
      final habit = await create('Ler');
      tick();
      await repository.softDelete(habit.id);

      final rows = await db.select(db.habits).get();
      expect(rows, hasLength(1));
      expect(rows.single.deletedAt, clock.now().toUtc());
      expect(rows.single.updatedAt, clock.now().toUtc());
    });

    test('hides the habit from watchAll and watchById', () async {
      final keep = await create('Keep');
      final habit = await create('Ler');
      await repository.softDelete(habit.id);

      expect(await watchedIds(), [keep.id]);
      expect(await repository.watchById(habit.id).first, isNull);
    });
  });

  group('saveOrder', () {
    test(
      'writes sort_order = index for every id and bumps updated_at',
      () async {
        final a = await create('A');
        final b = await create('B');
        final c = await create('C');
        tick();
        await repository.saveOrder([c.id, a.id, b.id]);

        expect(await watchedIds(), [c.id, a.id, b.id]);
        for (final (index, id) in [c.id, a.id, b.id].indexed) {
          final row = await rawRow(id);
          expect(row.sortOrder, index);
          expect(row.updatedAt, clock.now().toUtc());
        }
      },
    );

    test('rejects a list that is not every non-deleted id', () async {
      final a = await create('A');
      final b = await create('B');
      final deleted = await create('X');
      await repository.softDelete(deleted.id);

      await expectLater(repository.saveOrder([a.id]), throwsArgumentError);
      await expectLater(
        repository.saveOrder([a.id, b.id, deleted.id]),
        throwsArgumentError,
      );
      await expectLater(
        repository.saveOrder([a.id, a.id]),
        throwsArgumentError,
      );
      expect(await watchedIds(), [a.id, b.id]);
    });

    test('the order survives closing and reopening a file database', () async {
      final dir = Directory.systemTemp.createTempSync('habloom_test_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/habloom.sqlite');

      final first = createFileTestDatabase(file);
      final fileRepository = DriftHabitRepository(
        first.habitsDao,
        clock,
        UuidV7IdGenerator(),
      );
      Future<Habit> add(String name) => fileRepository.create(
        name: name,
        icon: HabitIcon.walk,
        schedule: const DailySchedule(),
        startDate: today,
      );
      final a = await add('A');
      final b = await add('B');
      final c = await add('C');
      await fileRepository.saveOrder([c.id, a.id, b.id]);
      await first.close();

      final reopened = createFileTestDatabase(file);
      addTearDown(reopened.close);
      final habits = await DriftHabitRepository(
        reopened.habitsDao,
        clock,
        UuidV7IdGenerator(),
      ).watchAll().first;
      expect([for (final h in habits) h.name], ['C', 'A', 'B']);
    });
  });
}
