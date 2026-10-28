import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/application/check_in_actions.dart';
import 'package:habloom/features/checkins/domain/check_in_window.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late ProviderContainer container;
  // Thursday.
  final today = LocalDate(2026, 10, 15);

  setUp(() {
    db = createTestDatabase();
    clock = FakeClock(DateTime(2026, 10, 15, 23, 58));
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
      ],
    );
  });
  tearDown(() => db.close());

  CheckInActions actions() => container.read(checkInActionsProvider.notifier);

  Future<List<LocalDate>> liveDates() async => [
    for (final row in await (db.select(
      db.checkIns,
    )..where((c) => c.deletedAt.isNull())).get())
      row.date,
  ];

  test('toggleToday reads the date at call time', () async {
    final ler = await seedHabit(db, name: 'Ler');
    await actions().toggleToday(ler);
    clock.advance(const Duration(minutes: 5));
    await actions().toggleToday(ler);

    expect(await liveDates(), unorderedEquals([today, today.plusDays(1)]));
  });

  test('toggle inside the window writes', () async {
    final ler = await seedHabit(db, name: 'Ler');
    await actions().toggle(ler, today.minusDays(7));
    expect(await liveDates(), [today.minusDays(7)]);
  });

  group('toggle outside the window throws and writes nothing', () {
    late Habit monWedFri;
    setUp(() async {
      monWedFri = await seedHabit(
        db,
        name: 'Correr',
        schedule: Schedule.fromWeekdays(const {1, 3, 5}),
      );
    });

    final cases = <(String, LocalDate)>[
      // Wednesday 10-07.
      ('today - 8', today.minusDays(8)),
      ('tomorrow (Fri)', today.plusDays(1)),
      ('unscheduled day (Tue)', today.minusDays(2)),
    ];
    for (final (description, date) in cases) {
      test(description, () async {
        await expectLater(
          actions().toggle(monWedFri, date),
          throwsA(isA<CheckInNotEditableException>()),
        );
        expect(await liveDates(), isEmpty);
      });
    }
  });

  group('toggle on an archived habit throws and writes nothing', () {
    for (final (description, offset) in [('today', 0), ('today - 1', 1)]) {
      test(description, () async {
        final archived = await seedHabit(db, name: 'Ler', archived: true);
        final before = await db.select(db.checkIns).get();
        await expectLater(
          actions().toggle(archived, today.minusDays(offset)),
          throwsA(isA<CheckInNotEditableException>()),
        );
        expect(await db.select(db.checkIns).get(), before);
      });
    }
  });
}
