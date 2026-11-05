import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:meta/meta.dart';

/// Where the app goes when it starts.
@immutable
sealed class LaunchDecision {
  const new();
}

/// Open Today; the stored progress stays as it is.
final class LaunchToday extends LaunchDecision {
  const new();

  @override
  bool operator ==(Object other) => other is LaunchToday;

  @override
  int get hashCode => (LaunchToday).hashCode;

  @override
  String toString() => 'LaunchToday()';
}

/// Open Today and mark the onboarding done: the device already has data.
final class LaunchTodayMarkDone extends LaunchDecision {
  const new();

  @override
  bool operator ==(Object other) => other is LaunchTodayMarkDone;

  @override
  int get hashCode => (LaunchTodayMarkDone).hashCode;

  @override
  String toString() => 'LaunchTodayMarkDone()';
}

/// Open the onboarding at [step].
final class LaunchOnboarding extends LaunchDecision {
  const new(this.step);

  final OnboardingStep step;

  @override
  bool operator ==(Object other) =>
      other is LaunchOnboarding && other.step == step;

  @override
  int get hashCode => step.hashCode;

  @override
  String toString() => 'LaunchOnboarding(${step.key})';
}

/// The "When the onboarding shows" rules of spec 008.
///
/// [hasAnyHabitRow] counts every habit row: active, archived and deleted.
LaunchDecision decideLaunch({
  required OnboardingProgress progress,
  required bool hasAnyHabitRow,
  required bool launchedFromNotification,
}) {
  if (launchedFromNotification) return const LaunchToday();
  return switch (progress) {
    OnboardingDone() => const LaunchToday(),
    // A habit created in the First habit step does not end the flow.
    OnboardingInProgress(:final step) => LaunchOnboarding(step),
    OnboardingNotStarted() when hasAnyHabitRow => const LaunchTodayMarkDone(),
    OnboardingNotStarted() => const LaunchOnboarding(OnboardingStep.welcome),
  };
}
