import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/application/check_in_repository_provider.dart';
import 'package:habloom/features/checkins/application/check_ins_providers.dart';

import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final today = LocalDate(2026, 10, 15);

  setUp(() {
    db = createTestDatabase();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 10, 15, 9))),
      ],
    );
  });
  tearDown(() => db.close());

  test('checkInsProvider emits seeded check-ins and updates', () async {
    final ler = await seedHabit(db, name: 'Ler');
    await seedCheckIn(db, ler, today.minusDays(1));

    final first = await waitForData(
      container,
      checkInsProvider,
      (list) => list.length == 1,
    );
    expect(first.single.date, today.minusDays(1));

    final listening = waitForData(
      container,
      checkInsProvider,
      (list) => list.length == 2,
    );
    await container.read(checkInRepositoryProvider).toggle(ler.id, today);
    expect([
      for (final c in await listening) c.date,
    ], unorderedEquals([today, today.minusDays(1)]));
  });

  test('completedDatesProvider groups dates by habit', () async {
    final ler = await seedHabit(db, name: 'Ler');
    final correr = await seedHabit(db, name: 'Correr');
    await seedCheckIns(db, ler, [today, today.minusDays(1)]);
    await seedCheckIn(db, correr, today);

    final grouped = await waitForData(
      container,
      completedDatesProvider,
      (map) => map.length == 2,
    );
    expect(grouped, {
      ler.id: {today, today.minusDays(1)},
      correr.id: {today},
    });
  });
}
