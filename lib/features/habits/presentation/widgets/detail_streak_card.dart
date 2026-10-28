import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/widgets/flame_icon.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The streak card of Habit detail: the flame, "N dias" and "seguidos ·
/// recorde: M dias"; at streak 0, "Comece hoje sua sequência" with no flame
/// and, once there is a record, "Recorde: M dias".
class DetailStreakCard extends StatelessWidget {
  const new({required this.streak, required this.best, super.key});

  final int streak;
  final int best;

  static const double _flameSize = 64;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final bodyStyle = textTheme.bodyMedium?.copyWith(
      color: colors.alertText,
      fontWeight: FontWeight.w500,
    );

    final Widget content;
    if (streak == 0) {
      content = MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.habitStreakNone,
              style: textTheme.titleLarge?.copyWith(
                color: colors.alertText,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (best > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.habitDetailRecord(best), style: bodyStyle),
            ],
          ],
        ),
      );
    } else {
      content = Semantics(
        container: true,
        label: l10n.habitDetailStreakSemantics(
          l10n.habitStreakDays(streak),
          l10n.habitDetailRecord(best),
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              const FlameIcon(size: _flameSize),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.habitDetailStreakCount(streak),
                      style: textTheme.displaySmall?.copyWith(
                        color: colors.alertText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      l10n.habitDetailStreakRecordLine(best),
                      style: bodyStyle,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.alertBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: content,
    );
  }
}
