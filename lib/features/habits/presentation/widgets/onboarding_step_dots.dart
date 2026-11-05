import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The onboarding step indicator: one dot per step shown on this device,
/// the current one highlighted. Read as a single "Passo N de M" node.
class OnboardingStepDots extends StatelessWidget {
  const new({required this.position, required this.total, super.key});

  /// 1-based position of the current step.
  final int position;

  /// Number of steps shown (3 or 4).
  final int total;

  static const double _dot = 8;
  static const double _currentWidth = 24;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).onboardingStepLabel(position, total),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= total; i++) ...[
              if (i > 1) const SizedBox(width: AppSpacing.sm),
              Container(
                key: ValueKey('onboarding-dot-$i'),
                width: i == position ? _currentWidth : _dot,
                height: _dot,
                decoration: BoxDecoration(
                  color: i == position ? colors.primary : colors.outlineStrong,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
