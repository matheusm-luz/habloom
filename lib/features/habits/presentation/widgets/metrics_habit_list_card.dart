import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habit_accent_colors.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/widgets/flame_icon.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/metrics_board.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// "Por hábito": one row per active habit, in the given order, or "Nenhum
/// hábito ativo." without any.
class MetricsHabitListCard extends StatelessWidget {
  const new({required this.rows, required this.onOpen, super.key});

  final List<MetricsHabitRow> rows;
  final ValueChanged<Habit> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.metricsByHabitTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  l10n.metricsNoActiveHabits,
                  style: textTheme.bodyMedium?.copyWith(
                    color: context.habloomColors.textSecondary,
                  ),
                ),
              )
            else
              for (final row in rows)
                MetricsHabitRowTile(row: row, onTap: () => onOpen(row.habit)),
          ],
        ),
      ),
    );
  }
}

/// A habit's name, streak and rate in the period, with a bar as long as the
/// rate in the habit's accent. A button that opens the Habit detail.
class MetricsHabitRowTile extends StatelessWidget {
  const new({required this.row, required this.onTap, super.key});

  final MetricsHabitRow row;
  final VoidCallback onTap;

  static const double _barHeight = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final percent = row.percent;
    final label = l10n.metricsHabitRowLabel(
      row.habit.name,
      percent == null
          ? l10n.metricsHabitRateEmpty
          : l10n.metricsHabitRate(percent),
      l10n.metricsHabitStreak(row.streak),
    );

    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.habit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (row.streak >= 1) ...[
                      const SizedBox(width: AppSpacing.sm),
                      const FlameIcon(),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${row.streak}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.flameText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      percent == null
                          ? l10n.habitDetailStatEmpty
                          : l10n.habitDetailStatPercent(percent),
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: SizedBox(
                    height: _barHeight,
                    child: ColoredBox(
                      color: colors.gardenSoil,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FractionallySizedBox(
                          widthFactor: (percent ?? 0) / 100,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: context.habitAccentColors.foreground(
                                row.habit.icon.accent,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
