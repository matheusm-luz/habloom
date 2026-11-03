import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// "Ponto de atenção": the habit missed most on a weekday, with a gentle
/// suggestion: a reminder when the habit has none (spec 006). Warm attention
/// style; read as one node.
class MetricsInsightCard extends StatelessWidget {
  const new({
    required this.habitName,
    required this.weekday,
    required this.hasReminder,
    super.key,
  });

  final String habitName;

  /// Whether the habit has a reminder; picks the closing line.
  final bool hasReminder;

  /// ISO weekday, Monday = 1.
  final int weekday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final bodyStyle = textTheme.bodyMedium?.copyWith(color: colors.alertText);
    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: colors.alertBackground,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    LucideIcons.circleAlert,
                    size: 20,
                    color: colors.alertText,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.metricsInsightTitle,
                    style: textTheme.titleMedium?.copyWith(
                      color: colors.alertText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.metricsInsightBody(
                habitName,
                insightWeekdayPhrase(l10n, weekday),
              ),
              style: bodyStyle,
            ),
            Text(
              hasReminder
                  ? l10n.metricsInsightSuggestion
                  : l10n.metricsInsightSuggestionReminder,
              style: bodyStyle,
            ),
          ],
        ),
      ),
    );
  }
}
