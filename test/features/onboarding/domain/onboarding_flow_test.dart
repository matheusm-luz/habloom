import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/onboarding/domain/onboarding_flow.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';

void main() {
  group('notificationsStepApplies', () {
    for (final runtime in [false, true]) {
      for (final access in NotificationAccess.values) {
        for (final requested in [false, true]) {
          final expected =
              runtime && access != NotificationAccess.granted && !requested;
          test('runtime: $runtime, ${access.name}, requested: $requested '
              '→ $expected', () {
            expect(
              OnboardingFlow.notificationsStepApplies(
                hasRuntimePermission: runtime,
                access: access,
                permissionRequested: requested,
              ),
              expected,
            );
          });
        }
      }
    }
  });

  group('steps', () {
    test('with notifications: 4 steps in order', () {
      expect(OnboardingFlow.steps(showNotifications: true), [
        OnboardingStep.welcome,
        OnboardingStep.streakShield,
        OnboardingStep.firstHabit,
        OnboardingStep.notifications,
      ]);
    });

    test('without notifications: 3 steps', () {
      expect(OnboardingFlow.steps(showNotifications: false), [
        OnboardingStep.welcome,
        OnboardingStep.streakShield,
        OnboardingStep.firstHabit,
      ]);
    });
  });

  group('next', () {
    for (final (step, show, expected)
        in <(OnboardingStep, bool, OnboardingStep?)>[
          (OnboardingStep.welcome, true, OnboardingStep.streakShield),
          (OnboardingStep.welcome, false, OnboardingStep.streakShield),
          (OnboardingStep.streakShield, true, OnboardingStep.firstHabit),
          (OnboardingStep.streakShield, false, OnboardingStep.firstHabit),
          (OnboardingStep.firstHabit, true, OnboardingStep.notifications),
          (OnboardingStep.firstHabit, false, null),
          (OnboardingStep.notifications, true, null),
          (OnboardingStep.notifications, false, null),
        ]) {
      test('${step.key}, show: $show → ${expected?.key}', () {
        expect(OnboardingFlow.next(step, showNotifications: show), expected);
      });
    }
  });

  group('previous', () {
    for (final (step, expected) in <(OnboardingStep, OnboardingStep?)>[
      (OnboardingStep.welcome, null),
      (OnboardingStep.streakShield, OnboardingStep.welcome),
      (OnboardingStep.firstHabit, OnboardingStep.streakShield),
      (OnboardingStep.notifications, OnboardingStep.firstHabit),
    ]) {
      test('${step.key} → ${expected?.key}', () {
        expect(OnboardingFlow.previous(step), expected);
      });
    }
  });

  group('position', () {
    for (final (step, show, expected) in <(OnboardingStep, bool, (int, int))>[
      (OnboardingStep.welcome, true, (1, 4)),
      (OnboardingStep.streakShield, true, (2, 4)),
      (OnboardingStep.streakShield, false, (2, 3)),
      (OnboardingStep.firstHabit, true, (3, 4)),
      (OnboardingStep.firstHabit, false, (3, 3)),
      (OnboardingStep.notifications, true, (4, 4)),
    ]) {
      test('${step.key}, show: $show → $expected', () {
        expect(
          OnboardingFlow.position(step, showNotifications: show),
          expected,
        );
      });
    }
  });
}
