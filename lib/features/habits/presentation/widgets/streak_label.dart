import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/widgets/flame_icon.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The streak under a habit's name: "Comece hoje sua sequência" (muted, no
/// flame) at 0, otherwise the flame and "N dias seguidos".
class StreakLabel extends StatelessWidget {
  const new({required this.streak, super.key});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(fontWeight: FontWeight.w500);

    if (streak == 0) {
      return Text(
        l10n.habitStreakNone,
        style: style?.copyWith(color: colors.textSecondary),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FlameIcon(),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            l10n.habitStreakDays(streak),
            style: style?.copyWith(color: colors.flameText),
          ),
        ),
      ],
    );
  }
}
