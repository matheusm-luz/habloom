import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/today_provider.dart';
import 'package:habloom/features/checkins/application/check_in_actions.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/domain/metrics_board.dart';
import 'package:habloom/features/metrics/application/metrics_providers.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';

import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late StreamController<LocalDate> todayController;
  late ProviderContainer container;
  final thursday = LocalDate(2026, 10, 15);

  setUp(() {
    db = createTestDatabase();
    todayController = StreamController<LocalDate>.broadcast();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 10, 15, 9))),
        // The midnight ticker itself is covered by today_provider_test.dart.
        todayProvider.overrideWith((ref) async* {
          yield thursday;
          yield* todayController.stream;
        }),
      ],
    );
  });
  tearDown(() async {
    await todayController.close();
    await db.close();
  });

  MetricsPeriodController controller() =>
      container.read(metricsPeriodControllerProvider.notifier);

  Future<MetricsBoard> boardWhere(bool Function(MetricsBoard) test) =>
      waitForData(container, metricsBoardProvider, test);

  group('MetricsPeriodController', () {
    test('opens on the week', () {
      expect(
        container.read(metricsPeriodControllerProvider),
        MetricsPeriod.week,
      );
    });

    test('keeps the selection with no listener', () async {
      final subscription = container.listen(
        metricsPeriodControllerProvider,
        (_, _) {},
      );
      controller().select(MetricsPeriod.month);
      subscription.close();
      // Let an auto-dispose run, if there were one.
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(metricsPeriodControllerProvider),
        MetricsPeriod.month,
      );
    });
  });

  group('metricsBoardProvider', () {
    test('emits a board and updates after a toggle', () async {
      final ler = await seedHabit(db, name: 'Ler');
      final correr = await seedHabit(db, name: 'Correr');
      await seedCheckIns(db, ler, [thursday]);

      final board = await boardWhere((b) => b.summary.checkIns == 1);
      expect(board.period, MetricsPeriod.week);
      expect(board.rows.map((r) => r.habit.id), [ler.id, correr.id]);

      final next = boardWhere((b) => b.summary.checkIns == 2);
      await container
          .read(checkInActionsProvider.notifier)
          .toggle(correr, thursday.minusDays(1));
      expect((await next).summary.checkIns, 2);
    });

    test('follows the selected period', () async {
      await seedHabit(db, name: 'Ler');
      await boardWhere((b) => b.hasHabits);
      final next = boardWhere((b) => b.period == MetricsPeriod.month);
      controller().select(MetricsPeriod.month);
      expect((await next).summary.points, hasLength(6));
    });

    test('drops deleted habits', () async {
      final ler = await seedHabit(db, name: 'Ler');
      await boardWhere((b) => b.rows.length == 1);
      final next = boardWhere((b) => !b.hasHabits);
      await container.read(habitRepositoryProvider).softDelete(ler.id);
      expect((await next).rows, isEmpty);
    });

    test('re-emits with the new today after midnight', () async {
      await seedHabit(db, name: 'Ler');
      controller().select(MetricsPeriod.month);
      await boardWhere((b) => b.hasHabits && b.period == MetricsPeriod.month);

      final next = boardWhere((b) => b.today == thursday.plusDays(1));
      todayController.add(thursday.plusDays(1));
      expect((await next).period, MetricsPeriod.month);
    });
  });
}
