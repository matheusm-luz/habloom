import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/onboarding_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/onboarding_illustrations.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';

import '../../../helpers/fake_reminders.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/screen.dart';

typedef _StepCase = ({
  OnboardingStep step,
  String title,
  List<String> actions,
  String label,
  Type? illustration,
});

void main() {
  const steps = <_StepCase>[
    (
      step: OnboardingStep.welcome,
      title: '1% melhor a cada dia',
      actions: ['Começar', 'Pular'],
      label: 'Passo 1 de 4',
      illustration: OnboardingGardenIllustration,
    ),
    (
      step: OnboardingStep.streakShield,
      title: 'Sua sequência cresce com você',
      actions: ['Continuar', 'Pular'],
      label: 'Passo 2 de 4',
      illustration: OnboardingStreakIllustration,
    ),
    (
      step: OnboardingStep.firstHabit,
      title: 'Seu primeiro hábito',
      actions: ['Criar hábito', 'Pular por agora'],
      label: 'Passo 3 de 4',
      illustration: null,
    ),
    (
      step: OnboardingStep.notifications,
      title: 'Quer um lembrete?',
      actions: ['Permitir notificações', 'Agora não'],
      label: 'Passo 4 de 4',
      illustration: OnboardingBellIllustration,
    ),
  ];

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );

  Future<void> open(WidgetTester tester, OnboardingStep step) async {
    await pumpHabloomApp(
      tester,
      onboarding: OnboardingInProgress(step, permissionRequested: false),
      notificationAccess: FakeNotificationAccessGateway(
        state: NotificationAccess.blocked,
      ),
    );
    await settle(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    if (step == OnboardingStep.firstHabit) {
      expect(find.byType(HabitFormScreen), findsOneWidget);
    }
  }

  for (final c in steps) {
    for (final size in const [smallScreen, Size(412, 915)]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('${c.step.key} at ${size.width.toInt()} dp, text ×$scale: '
            'no overflow, actions on screen', (tester) async {
          setScreen(tester, size: size, textScale: scale);
          await open(tester, c.step);

          expect(tester.takeException(), isNull);
          for (final action in c.actions) {
            expect(isOnScreen(tester, button(action)), isTrue, reason: action);
          }
        });
      }
    }

    testWidgets('${c.step.key}: guidelines, header, dots, decorative '
        'illustration', (tester) async {
      final semantics = tester.ensureSemantics();
      setScreen(tester);
      await open(tester, c.step);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      expect(
        tester.getSemantics(find.text(c.title)),
        matchesSemantics(label: c.title, isHeader: true),
      );
      expect(find.bySemanticsLabel(c.label), findsOneWidget);
      if (c.illustration case final type?) {
        // Its root excludes the whole subtree from semantics.
        final exclude = tester.widget<ExcludeSemantics>(
          find
              .descendant(
                of: find.byType(type),
                matching: find.byType(ExcludeSemantics),
              )
              .first,
        );
        expect(exclude.excluding, isTrue);
      }
      semantics.dispose();
    });
  }
}
