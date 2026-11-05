import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/onboarding_screen.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';
import 'package:habloom/features/habits/presentation/widgets/reminder_field.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../helpers/fake_reminders.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeNotificationAccessGateway gateway;

  setUp(() {
    db = createTestDatabase();
    gateway = FakeNotificationAccessGateway(state: NotificationAccess.blocked);
  });

  OnboardingInProgress at(OnboardingStep step) =>
      OnboardingInProgress(step, permissionRequested: false);

  Future<void> open(
    WidgetTester tester, {
    OnboardingStep step = OnboardingStep.welcome,
    Locale locale = const Locale('pt', 'BR'),
  }) async {
    await pumpHabloomApp(
      tester,
      database: db,
      onboarding: at(step),
      notificationAccess: gateway,
      deviceLocale: locale,
    );
    await settle(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  }

  Future<OnboardingProgress> stored(WidgetTester tester) async =>
      (await tester.runAsync(() => readOnboardingProgress(db)))!;

  Future<List<HabitRow>> rows(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.habits).get()))!;

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.tap(button(label));
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }

  void expectStepLabel(String label) =>
      expect(find.bySemanticsLabel(label), findsOneWidget);

  void expectToday() {
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  }

  Future<void> saveHabit(WidgetTester tester, String name) async {
    await tester.enterText(find.byType(TextField), name);
    await tester.pump();
    await tapButton(tester, 'Criar hábito');
  }

  group('Welcome and Streak and shield (AC4, AC5, AC15)', () {
    testWidgets('Welcome shows the garden, copy and "Passo 1 de 4"', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      expect(find.byType(GardenTile), findsNWidgets(4));
      expect(find.text('1% melhor a cada dia'), findsOneWidget);
      expect(
        find.text(
          'Pequenas ações, repetidas todos os dias, viram grandes mudanças. '
          'O Habloom ajuda você a cuidar delas.',
        ),
        findsOneWidget,
      );
      expect(button('Começar'), findsOneWidget);
      expect(button('Pular'), findsOneWidget);
      expectStepLabel('Passo 1 de 4');
      semantics.dispose();
    });

    testWidgets('"Começar" → Streak and shield; back → Welcome (AC4)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      await tapButton(tester, 'Começar');

      expect(find.text('Sua sequência cresce com você'), findsOneWidget);
      expect(button('Continuar'), findsOneWidget);
      expectStepLabel('Passo 2 de 4');
      expect(await stored(tester), at(OnboardingStep.streakShield));

      await back(tester);
      expect(find.text('1% melhor a cada dia'), findsOneWidget);
      expect(await stored(tester), at(OnboardingStep.welcome));
      semantics.dispose();
    });

    for (final step in [OnboardingStep.welcome, OnboardingStep.streakShield]) {
      testWidgets('"Pular" on ${step.key} → Today, done, nothing asked (AC5)', (
        tester,
      ) async {
        await open(tester, step: step);
        await tapButton(tester, 'Pular');

        expectToday();
        expect(await stored(tester), const OnboardingDone());
        expect(gateway.requestCount, 0);
      });
    }
  });

  group('First habit and Notifications (AC6–AC9, AC15)', () {
    testWidgets('"Continuar" → the form, "Passo 3 de 4"; back → Streak', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, step: OnboardingStep.streakShield);
      await tapButton(tester, 'Continuar');

      expect(find.byType(HabitFormScreen), findsOneWidget);
      expect(find.text('Seu primeiro hábito'), findsOneWidget);
      expectStepLabel('Passo 3 de 4');

      await back(tester);
      expect(find.text('Sua sequência cresce com você'), findsOneWidget);
      expect(await stored(tester), at(OnboardingStep.streakShield));
      semantics.dispose();
    });

    testWidgets('saving creates the habit today → Notifications (AC6)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, step: OnboardingStep.firstHabit);
      await saveHabit(tester, 'Ler');

      final created = (await rows(tester)).single;
      expect(created.name, 'Ler');
      expect(created.startDate.toIsoString(), '2026-10-15');
      expect(find.text('Quer um lembrete?'), findsOneWidget);
      expect(find.byIcon(LucideIcons.bell), findsOneWidget);
      expectStepLabel('Passo 4 de 4');
      semantics.dispose();
    });

    testWidgets('"Pular por agora" → no habit, Notifications (AC7)', (
      tester,
    ) async {
      await open(tester, step: OnboardingStep.firstHabit);
      await tapButton(tester, 'Pular por agora');

      expect(await rows(tester), isEmpty);
      expect(find.text('Quer um lembrete?'), findsOneWidget);
    });

    for (final answer in [
      NotificationAccess.granted,
      NotificationAccess.denied,
    ]) {
      testWidgets('"Permitir notificações" asks once → Today on '
          '${answer.name} (AC8)', (tester) async {
        gateway.requestResult = answer;
        await open(tester, step: OnboardingStep.notifications);
        await tapButton(tester, 'Permitir notificações');

        expect(gateway.requestCount, 1);
        expectToday();
        expect(await stored(tester), const OnboardingDone());
      });
    }

    testWidgets('"Agora não" → Today without asking (AC8)', (tester) async {
      await open(tester, step: OnboardingStep.notifications);
      await tapButton(tester, 'Agora não');

      expect(gateway.requestCount, 0);
      expectToday();
      expect(await stored(tester), const OnboardingDone());
    });

    testWidgets('access granted: "Passo 3 de 3", save → Today (AC9)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      gateway.state = NotificationAccess.granted;
      await open(tester, step: OnboardingStep.firstHabit);
      expectStepLabel('Passo 3 de 3');

      await saveHabit(tester, 'Ler');
      expectToday();
      expect(find.text('Ler'), findsOneWidget);
      expect(await stored(tester), const OnboardingDone());
      semantics.dispose();
    });

    testWidgets('no runtime permission: 3 dots (AC9)', (tester) async {
      final semantics = tester.ensureSemantics();
      gateway.runtimePermission = false;
      await open(tester);
      expectStepLabel('Passo 1 de 3');
      semantics.dispose();
    });

    testWidgets('reminder turned on in the form: asked there, dots 4 → 3, '
        'save → Today (AC9)', (tester) async {
      final semantics = tester.ensureSemantics();
      gateway.state = NotificationAccess.denied;
      await open(tester, step: OnboardingStep.firstHabit);
      expectStepLabel('Passo 3 de 4');

      await tester.enterText(find.byType(TextField), 'Ler');
      await tester.pump();
      final toggle = find.descendant(
        of: find.byType(ReminderField),
        matching: find.byType(Switch),
      );
      final formScroll = find
          .descendant(
            of: find.byType(HabitFormScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(toggle, 100, scrollable: formScroll);
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await settle(tester);

      expect(gateway.requestCount, 1);
      await tester.drag(formScroll, const Offset(0, 2000));
      await tester.pumpAndSettle();
      expectStepLabel('Passo 3 de 3');
      expect(
        await stored(tester),
        const OnboardingInProgress(
          OnboardingStep.firstHabit,
          permissionRequested: true,
        ),
      );

      await tapButton(tester, 'Criar hábito');
      expectToday();
      expect(gateway.requestCount, 1);
      semantics.dispose();
    });

    testWidgets('back on Notifications leaves the screen, progress kept', (
      tester,
    ) async {
      await open(tester, step: OnboardingStep.notifications);
      final handled = await tester.binding.handlePopRoute();
      await settle(tester);

      // Nothing left to pop: the system closes the app.
      expect(handled, isFalse);
      expect(await stored(tester), at(OnboardingStep.notifications));
    });
  });

  group('en-US (AC16)', () {
    const en = Locale('en', 'US');

    testWidgets('Welcome, Streak and shield, First habit', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, locale: en);
      expect(find.text('1% better every day'), findsOneWidget);
      expect(
        find.text(
          'Small actions, repeated every day, turn into big changes. '
          'Habloom helps you look after them.',
        ),
        findsOneWidget,
      );
      expect(button('Get started'), findsOneWidget);
      expect(button('Skip'), findsOneWidget);

      await tapButton(tester, 'Get started');
      expect(find.text('Your streak grows with you'), findsOneWidget);
      expect(button('Continue'), findsOneWidget);
      expectStepLabel('Step 2 of 4');

      await tapButton(tester, 'Continue');
      expect(find.text('Your first habit'), findsOneWidget);
      expect(button('Skip for now'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('Notifications', (tester) async {
      await open(tester, step: OnboardingStep.notifications, locale: en);
      expect(find.text('Want a reminder?'), findsOneWidget);
      expect(
        find.text(
          "We'll remind you at the time you choose, only on the habit's "
          'days. You can change this anytime.',
        ),
        findsOneWidget,
      );
      expect(button('Allow notifications'), findsOneWidget);
      expect(button('Not now'), findsOneWidget);
    });
  });
}
