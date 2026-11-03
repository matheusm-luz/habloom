import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/metrics/domain/habit_stats.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The three stat tiles of Habit detail, side by side: completion rate,
/// times done and days since start.
class StatTiles extends StatelessWidget {
  const new({required this.stats, super.key});

  final HabitStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final percent = stats.completionPercent;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: StatTile(
              value: percent == null
                  ? l10n.habitDetailStatEmpty
                  : l10n.habitDetailStatPercent(percent),
              label: l10n.habitDetailStatRateLabel,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: StatTile(
              value: '${stats.timesDone}',
              label: l10n.habitDetailStatDoneLabel(stats.timesDone),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: StatTile(
              value: '${stats.daysSinceStart}',
              label: l10n.habitDetailStatDaysLabel(stats.daysSinceStart),
            ),
          ),
        ],
      ),
    );
  }
}

/// A big [value] over its [label], read as one node.
///
/// [emphasized] fills the tile with `primary` and draws the text in
/// `onPrimary`. [semanticsLabel], when set, replaces the merged text as the
/// tile's only label.
class StatTile extends StatelessWidget {
  const new({
    required this.value,
    required this.label,
    this.emphasized = false,
    this.semanticsLabel,
    super.key,
  });

  final String value;
  final String label;
  final bool emphasized;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final tile = Card(
      margin: EdgeInsets.zero,
      color: emphasized ? colors.primary : null,
      shape: emphasized
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        child: Column(
          children: [
            Text(
              value,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: emphasized ? colors.onPrimary : null,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: emphasized ? colors.onPrimary : colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
    return switch (semanticsLabel) {
      final label? => Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: tile,
      ),
      null => MergeSemantics(child: tile),
    };
  }
}
