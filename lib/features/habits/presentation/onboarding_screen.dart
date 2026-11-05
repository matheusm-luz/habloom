import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/features/habits/presentation/habit_form_first_run.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/onboarding_illustrations.dart';
import 'package:habloom/features/habits/presentation/widgets/onboarding_intro_page.dart';
import 'package:habloom/features/habits/presentation/widgets/onboarding_step_dots.dart';
import 'package:habloom/features/onboarding/application/onboarding_controller.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The first-run flow (spec 008): Welcome, Streak and shield, First habit
/// and, when it applies, Notifications. Lives in `habits/presentation/`
/// because it reuses the habit form and the garden tiles.
///
/// When the flow ends it opens Today with `go`, which replaces the whole
/// stack: back on Today then closes the app (AC10).
class OnboardingScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _left = false;

  OnboardingController get _controller =>
      ref.read(onboardingControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    ref.listenManual(onboardingControllerProvider, (_, next) {
      // A failure to read the progress never traps the user here.
      if (next.hasError || (next.value?.finished ?? false)) _openToday();
    }, fireImmediately: true);
  }

  void _openToday() {
    if (_left) return;
    _left = true;
    // Not during a build: the first value can arrive from initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(AppRoutes.today);
    });
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(onboardingControllerProvider).value;
    // A local read: show nothing (not a spinner) until the step is known.
    if (view == null || view.finished) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final step = view.step;

    return PopScope(
      // Welcome and Notifications: back closes the app, the progress is kept
      // and the next start resumes there. First habit: the form handles it.
      canPop:
          step == OnboardingStep.welcome ||
          step == OnboardingStep.notifications,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && step == OnboardingStep.streakShield) {
          unawaited(_controller.back());
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(key: ValueKey(step), child: _page(context, view)),
      ),
    );
  }

  Widget _page(BuildContext context, OnboardingViewState view) {
    final l10n = AppLocalizations.of(context);
    final controller = _controller;
    return switch (view.step) {
      OnboardingStep.welcome => OnboardingIntroPage(
        position: view.position,
        total: view.total,
        illustration: const OnboardingGardenIllustration(),
        title: l10n.onboardingWelcomeTitle,
        body: l10n.onboardingWelcomeBody,
        primaryLabel: l10n.onboardingWelcomeStart,
        onPrimary: () => unawaited(controller.next()),
        onSkip: () => unawaited(controller.skip()),
      ),
      OnboardingStep.streakShield => OnboardingIntroPage(
        position: view.position,
        total: view.total,
        illustration: const OnboardingStreakIllustration(),
        title: l10n.onboardingStreakTitle,
        body: l10n.onboardingStreakBody,
        primaryLabel: l10n.onboardingStreakContinue,
        onPrimary: () => unawaited(controller.next()),
        onSkip: () => unawaited(controller.skip()),
      ),
      OnboardingStep.firstHabit => HabitFormScreen(
        firstRun: HabitFormFirstRun(
          header: OnboardingStepDots(
            position: view.position,
            total: view.total,
          ),
          onSaved: () => unawaited(controller.habitSaved()),
          onSkip: () => unawaited(controller.skipHabit()),
          onBack: () => unawaited(controller.back()),
          onPermissionRequested: () =>
              unawaited(controller.permissionRequestedInForm()),
        ),
      ),
      OnboardingStep.notifications => OnboardingIntroPage(
        position: view.position,
        total: view.total,
        illustration: const OnboardingBellIllustration(),
        title: l10n.onboardingNotificationsTitle,
        body: l10n.onboardingNotificationsBody,
        primaryLabel: l10n.onboardingNotificationsAllow,
        onPrimary: () => unawaited(controller.allowNotifications()),
        secondaryLabel: l10n.onboardingNotificationsLater,
        onSecondary: () => unawaited(controller.declineNotifications()),
      ),
    };
  }
}
