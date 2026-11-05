import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/presentation/widgets/onboarding_step_dots.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The layout of the explanation steps (Welcome, Streak and shield,
/// Notifications): dots and an optional "Pular" on top, the illustration,
/// title and body in a scroll view, and the buttons pinned at the bottom so
/// they stay reachable at any font size.
class OnboardingIntroPage extends StatelessWidget {
  const new({
    required this.position,
    required this.total,
    required this.illustration,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.onSkip,
    super.key,
  });

  final int position;
  final int total;
  final Widget illustration;
  final String title;
  final String body;
  final String primaryLabel;
  final VoidCallback onPrimary;

  /// A text button under the primary one ("Agora não").
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// "Pular" in the top bar; hidden when `null`.
  final VoidCallback? onSkip;

  static const _touch = Size(AppSizes.minTouchTarget, AppSizes.minTouchTarget);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final secondary = secondaryLabel;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minTouchTarget,
                ),
                child: Row(
                  children: [
                    OnboardingStepDots(position: position, total: total),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: switch (onSkip) {
                          final skip? => TextButton(
                            onPressed: skip,
                            style: TextButton.styleFrom(minimumSize: _touch),
                            child: Text(
                              l10n.onboardingSkip,
                              textAlign: TextAlign.end,
                            ),
                          ),
                          null => const SizedBox.shrink(),
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.xxl),
                    illustration,
                    const SizedBox(height: AppSpacing.xxl),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
                  if (secondary != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: onSecondary,
                      style: TextButton.styleFrom(minimumSize: _touch),
                      child: Text(secondary),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
