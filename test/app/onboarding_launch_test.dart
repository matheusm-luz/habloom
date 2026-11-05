import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/features/habits/data/drift_habit_repository.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/onboarding_screen.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/today_empty_state.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';

import '../helpers/fake_notifications_plugin.dart';
import '../helpers/fake_reminders.dart';
import '../helpers/habit_fixtures.dart';
import '../helpers/provider_helpers.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());

  const bodyTap = NotificationResponse(
    notificationResponseType: NotificationResponseType.selectedNotification,
  );

  OnboardingInProgress at(OnboardingStep step) =>
      OnboardingInProgress(step, permissionRequested: false);

  Future<OnboardingProgress> stored(WidgetTester tester) async =>
      (await tester.runAsync(() => readOnboardingProgress(db)))!;

  Future<ProviderContainer> start(
    WidgetTester tester, {
    required OnboardingProgress? onboarding,
    FakeNotificationAccessGateway? gateway,
    FakeNotificationsPlugin? plugin,
  }) async {
    final container = await pumpHabloomApp(
      tester,
      database: db,
      onboarding: onboarding,
      notificationAccess: gateway,
      notificationsPlugin: plugin,
    );
    await settle(tester);
    return container;
  }

  /// Ends this app instance, as a process kill would, so the next [start]
  /// builds every provider again.
  Future<void> kill(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(tester);
  }

  void expectOnboardingAt(String title) {
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text(title), findsOneWidget);
  }

  void expectToday() {
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  }

  Future<void> softDeleteAll(WidgetTester tester) => tester.runAsync(() async {
    final repository = DriftHabitRepository(
      db.habitsDao,
      FixedClock(defaultTestNow),
      UuidV7IdGenerator(),
    );
    for (final habit in await repository.getAll()) {
      await repository.softDelete(habit.id);
    }
  });

  group('launch decisions (AC1, AC2, AC3, AC10, AC12)', () {
    testWidgets('fresh install → Welcome, stored at welcome (AC1)', (
      tester,
    ) async {
      await start(tester, onboarding: null);
      expectOnboardingAt('1% melhor a cada dia');
      expect(await stored(tester), at(OnboardingStep.welcome));
    });

    for (final (label, seed) in <(String, Future<void> Function())>[
      ('an active', () => seedHabit(db, name: 'Ler')),
      ('an archived', () => seedHabit(db, name: 'Ler', archived: true)),
      (
        'a soft-deleted',
        () async {
          final habit = await seedHabit(db, name: 'Ler');
          await DriftHabitRepository(
            db.habitsDao,
            FixedClock(defaultTestNow),
            UuidV7IdGenerator(),
          ).softDelete(habit.id);
        },
      ),
    ]) {
      testWidgets('not started with $label habit → Today, done (AC2)', (
        tester,
      ) async {
        await tester.runAsync(seed);
        await start(tester, onboarding: null);
        expectToday();
        expect(await stored(tester), const OnboardingDone());
      });
    }

    testWidgets('done, no habits → Today empty state (AC3)', (tester) async {
      await start(tester, onboarding: const OnboardingDone());
      expectToday();
      expect(find.byType(TodayEmptyState), findsOneWidget);
    });

    testWidgets('done, every habit deleted → Today (AC12)', (tester) async {
      await tester.runAsync(() => seedHabit(db, name: 'Ler'));
      await softDeleteAll(tester);
      await start(tester, onboarding: const OnboardingDone());
      expectToday();
    });

    Future<void> expectOnlyToday(
      WidgetTester tester,
      ProviderContainer container,
    ) async {
      expectToday();
      final config = container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration;
      expect(config.uri.path, AppRoutes.today);
      expect(config.matches, hasLength(1));
      expect(await tester.binding.handlePopRoute(), isFalse);
    }

    testWidgets('after finishing, back on Today closes the app (AC10)', (
      tester,
    ) async {
      final container = await start(
        tester,
        onboarding: null,
        gateway: FakeNotificationAccessGateway(),
      );
      await tester.tap(find.text('Começar'));
      await settle(tester);
      await tester.tap(find.text('Continuar'));
      await settle(tester);
      await tester.tap(find.text('Pular por agora'));
      await settle(tester);

      await expectOnlyToday(tester, container);
      expect(await stored(tester), const OnboardingDone());
    });

    testWidgets('after skipping, back on Today closes the app (AC10)', (
      tester,
    ) async {
      final container = await start(tester, onboarding: null);
      await tester.tap(find.text('Pular'));
      await settle(tester);

      await expectOnlyToday(tester, container);
    });
  });

  group('resume and notification launches (AC11, AC13)', () {
    testWidgets('left on Streak and shield → resumes there', (tester) async {
      await start(tester, onboarding: at(OnboardingStep.streakShield));
      expectOnboardingAt('Sua sequência cresce com você');
    });

    testWidgets('left on First habit with input → an empty form, no habit', (
      tester,
    ) async {
      await start(tester, onboarding: at(OnboardingStep.firstHabit));
      expect(find.byType(HabitFormScreen), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Ler');
      await tester.pump();

      await kill(tester);
      await start(tester, onboarding: null);

      expect(find.byType(HabitFormScreen), findsOneWidget);
      expect(find.text('Seu primeiro hábito'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      expect(await tester.runAsync(() => db.select(db.habits).get()), isEmpty);
      expect(await stored(tester), at(OnboardingStep.firstHabit));
    });

    testWidgets('left on Notifications, conditions hold → Notifications', (
      tester,
    ) async {
      await tester.runAsync(() => seedHabit(db, name: 'Ler'));
      await start(
        tester,
        onboarding: at(OnboardingStep.notifications),
        gateway: FakeNotificationAccessGateway(
          state: NotificationAccess.blocked,
        ),
      );
      expectOnboardingAt('Quer um lembrete?');
    });

    testWidgets('left on Notifications, access granted since → Today, done', (
      tester,
    ) async {
      await tester.runAsync(() => seedHabit(db, name: 'Ler'));
      await start(
        tester,
        onboarding: at(OnboardingStep.notifications),
        gateway: FakeNotificationAccessGateway(),
      );
      expectToday();
      expect(await stored(tester), const OnboardingDone());
    });

    testWidgets('a notification launch on a fresh install → Today, nothing '
        'stored (AC13)', (tester) async {
      final plugin = FakeNotificationsPlugin()
        ..launchDetails = const NotificationAppLaunchDetails(
          true,
          notificationResponse: bodyTap,
        );
      await start(tester, onboarding: null, plugin: plugin);
      expectToday();
      expect(await stored(tester), const OnboardingNotStarted());
    });

    testWidgets('a tap while on Streak and shield → Today; the next start '
        'resumes there (AC13)', (tester) async {
      final plugin = FakeNotificationsPlugin();
      await start(
        tester,
        onboarding: at(OnboardingStep.streakShield),
        plugin: plugin,
      );
      expectOnboardingAt('Sua sequência cresce com você');

      plugin.onResponse!(bodyTap);
      await settle(tester);
      expectToday();
      expect(await stored(tester), at(OnboardingStep.streakShield));

      await kill(tester);
      await start(tester, onboarding: null);
      expectOnboardingAt('Sua sequência cresce com você');
    });
  });
}
