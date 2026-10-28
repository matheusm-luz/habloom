import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/today_provider.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/agenda/application/agenda_providers.dart';
import 'package:habloom/features/agenda/domain/agenda_page.dart';
import 'package:habloom/features/checkins/application/check_in_actions.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';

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
  final october = YearMonth(2026, 10);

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

  AgendaViewController controller() =>
      container.read(agendaViewControllerProvider.notifier);

  AgendaView view() => container.read(agendaViewControllerProvider);

  Future<AgendaPage> pageWhere(bool Function(AgendaPage) test) =>
      waitForData(container, agendaPageProvider, test);

  group('AgendaViewController', () {
    test('opens on the current month with today selected', () {
      container.listen(agendaViewControllerProvider, (_, _) {});
      expect(view(), AgendaView(month: october, selected: thursday));
    });

    test('another month selects nothing; back selects today', () {
      container.listen(agendaViewControllerProvider, (_, _) {});
      controller().showPreviousMonth();
      expect(view(), AgendaView(month: YearMonth(2026, 9), selected: null));
      controller().showNextMonth();
      expect(view(), AgendaView(month: october, selected: thursday));
    });

    test('select keeps a future date', () {
      container.listen(agendaViewControllerProvider, (_, _) {});
      controller().select(LocalDate(2026, 10, 20));
      expect(view().selected, LocalDate(2026, 10, 20));
      expect(view().month, october);
    });
  });

  group('agendaPageProvider', () {
    test('emits a page and updates after a toggle', () async {
      final ler = await seedHabit(db, name: 'Ler');
      await seedHabit(db, name: 'Correr');
      await seedCheckIns(db, ler, [thursday]);

      final page = await pageWhere((p) => p.selected?.day.progress.done == 1);
      expect(page.month, october);
      expect(page.selected!.day.date, thursday);
      expect(page.selected!.rows, hasLength(2));

      final yesterday = thursday.minusDays(1);
      controller().select(yesterday);
      await pageWhere((p) => p.selected?.day.date == yesterday);

      final next = pageWhere((p) => p.selected?.day.progress.done == 1);
      await container
          .read(checkInActionsProvider.notifier)
          .toggle(ler, yesterday);
      expect(
        (await next).selected!.day.progress,
        const DailyProgress(done: 1, total: 2),
      );
    });

    test('re-emits with the new today after midnight', () async {
      await seedHabit(db, name: 'Ler');
      final before = await pageWhere((p) => p.hasHabits);
      expect(
        before.cells.whereType<GardenDay>().singleWhere((d) => d.isToday).date,
        thursday,
      );

      final next = pageWhere(
        (p) => p.cells.whereType<GardenDay>().any(
          (d) => d.isToday && d.date == thursday.plusDays(1),
        ),
      );
      todayController.add(thursday.plusDays(1));
      final after = await next;
      expect(after.month, october);
      expect(after.selected!.day.date, thursday);
    });

    test('clamps a month past the range', () async {
      final old = await seedHabit(
        db,
        name: 'Old',
        startDate: LocalDate(2026, 8, 10),
      );
      await seedHabit(db, name: 'New');
      await pageWhere((p) => p.hasHabits);
      controller()
        ..showPreviousMonth()
        ..showPreviousMonth();
      await pageWhere((p) => p.month == YearMonth(2026, 8));

      final next = pageWhere((p) => !p.canShowPrevious && p.month == october);
      await container.read(habitRepositoryProvider).softDelete(old.id);
      expect((await next).month, october);
      expect(view().month, YearMonth(2026, 8));
    });
  });
}
