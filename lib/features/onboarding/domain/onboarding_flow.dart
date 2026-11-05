import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';

/// The order of the first-run steps on this device.
abstract final class OnboardingFlow {
  /// Whether the Notifications step is shown: the OS has a runtime
  /// permission (Android 13+), it is not granted, and the habit form did not
  /// already ask for it.
  static bool notificationsStepApplies({
    required bool hasRuntimePermission,
    required NotificationAccess access,
    required bool permissionRequested,
  }) =>
      hasRuntimePermission &&
      access != NotificationAccess.granted &&
      !permissionRequested;

  /// The steps shown, in order: 4, or 3 without Notifications.
  static List<OnboardingStep> steps({required bool showNotifications}) => [
    for (final step in OnboardingStep.values)
      if (showNotifications || step != OnboardingStep.notifications) step,
  ];

  /// The step after [step], or `null` when the flow is finished.
  static OnboardingStep? next(
    OnboardingStep step, {
    required bool showNotifications,
  }) {
    final shown = steps(showNotifications: showNotifications);
    final index = shown.indexOf(step);
    if (index < 0 || index + 1 >= shown.length) return null;
    return shown[index + 1];
  }

  /// The step before [step], or `null` on the first one.
  static OnboardingStep? previous(OnboardingStep step) =>
      step.index == 0 ? null : OnboardingStep.values[step.index - 1];

  /// The 1-based position of [step] and the number of steps shown, for the
  /// step indicator.
  static (int, int) position(
    OnboardingStep step, {
    required bool showNotifications,
  }) {
    final shown = steps(showNotifications: showNotifications);
    final index = shown.indexOf(step);
    // Notifications is only current while it is shown; clamp just in case.
    return (index < 0 ? shown.length : index + 1, shown.length);
  }
}
