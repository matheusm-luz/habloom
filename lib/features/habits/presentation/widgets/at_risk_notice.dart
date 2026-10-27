import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// "Sequência em risco" inside a habit card, while the shield is in use.
/// With 1 miss left: "faça hoje para não perder…"; with more:
/// "você perdeu o último dia. Faça hoje para proteger…".
class AtRiskNotice extends StatelessWidget {
  const new({required this.streak, required this.missesLeft, super.key});

  final int streak;
  final int missesLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.alertBackground,
        borderRadius: BorderRadius.circular(AppRadius.notice),
      ),
      child: Text(
        missesLeft <= 1
            ? l10n.habitAtRiskLastChance(streak)
            : l10n.habitAtRiskProtect(streak),
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: colors.alertText, fontWeight: FontWeight.w500),
      ),
    );
  }
}
