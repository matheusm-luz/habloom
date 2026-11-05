import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/onboarding/domain/launch_decision.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';

void main() {
  final progresses = <OnboardingProgress>[
    const OnboardingNotStarted(),
    const OnboardingDone(),
    for (final step in OnboardingStep.values)
      for (final requested in [false, true])
        OnboardingInProgress(step, permissionRequested: requested),
  ];

  group('launched from a notification', () {
    for (final progress in progresses) {
      for (final rows in [false, true]) {
        test('$progress, rows: $rows → today', () {
          expect(
            decideLaunch(
              progress: progress,
              hasAnyHabitRow: rows,
              launchedFromNotification: true,
            ),
            const LaunchToday(),
          );
        });
      }
    }
  });

  group('normal start', () {
    for (final rows in [false, true]) {
      test('done, rows: $rows → today (AC3, AC12)', () {
        expect(
          decideLaunch(
            progress: const OnboardingDone(),
            hasAnyHabitRow: rows,
            launchedFromNotification: false,
          ),
          const LaunchToday(),
        );
      });

      for (final step in OnboardingStep.values) {
        test('in progress at ${step.key}, rows: $rows → that step', () {
          expect(
            decideLaunch(
              progress: OnboardingInProgress(step, permissionRequested: false),
              hasAnyHabitRow: rows,
              launchedFromNotification: false,
            ),
            LaunchOnboarding(step),
          );
        });
      }
    }

    test('not started with habit rows → today, mark done (AC2)', () {
      expect(
        decideLaunch(
          progress: const OnboardingNotStarted(),
          hasAnyHabitRow: true,
          launchedFromNotification: false,
        ),
        const LaunchTodayMarkDone(),
      );
    });

    test('not started without habit rows → welcome (AC1)', () {
      expect(
        decideLaunch(
          progress: const OnboardingNotStarted(),
          hasAnyHabitRow: false,
          launchedFromNotification: false,
        ),
        const LaunchOnboarding(OnboardingStep.welcome),
      );
    });
  });
}
