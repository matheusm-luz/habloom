import 'dart:async';

import 'package:habloom/core/settings/app_settings_providers.dart';
import 'package:habloom/features/habits/application/habit_repository_provider.dart';
import 'package:habloom/features/onboarding/domain/launch_decision.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/reminders/application/reminder_startup.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'launch_destination.g.dart';

/// The first screen the app opens.
enum LaunchDestination { today, onboarding }

/// Decides once, at start, whether the app opens Today or the onboarding,
/// and stores what that implies: `done` for a device that already has data,
/// `inProgress(welcome)` when the flow starts.
@Riverpod(keepAlive: true)
Future<LaunchDestination> launchDestination(Ref ref) async {
  final launchedFromNotification = await _launchedFromNotification(ref);

  final store = ref.read(appSettingsStoreProvider);
  final progress = OnboardingProgressCodec.decode(
    await store.read(OnboardingProgressCodec.settingsKey),
  );
  final decision = decideLaunch(
    progress: progress,
    hasAnyHabitRow: await ref.read(habitRepositoryProvider).hasAnyRow(),
    launchedFromNotification: launchedFromNotification,
  );

  Future<void> write(OnboardingProgress value) => store.write(
    OnboardingProgressCodec.settingsKey,
    OnboardingProgressCodec.encode(value),
  );

  switch (decision) {
    case LaunchToday():
      return LaunchDestination.today;
    case LaunchTodayMarkDone():
      await write(const OnboardingDone());
      return LaunchDestination.today;
    case LaunchOnboarding(:final step):
      if (progress is OnboardingNotStarted) {
        await write(OnboardingInProgress(step, permissionRequested: false));
      }
      return LaunchDestination.onboarding;
  }
}

/// Whether a notification launched the app. The first error of the plugin
/// startup counts as "no": Riverpod retries a failed provider, and its
/// `future` would keep the launch screen waiting meanwhile.
Future<bool> _launchedFromNotification(Ref ref) {
  final completer = Completer<bool>();
  ref.listen(reminderStartupProvider, (_, next) {
    if (completer.isCompleted) return;
    // While retrying, the state is loading with the error kept.
    if (next.hasError) {
      completer.complete(false);
    } else if (next case AsyncData(:final value)) {
      completer.complete(value);
    }
  }, fireImmediately: true);
  return completer.future;
}
