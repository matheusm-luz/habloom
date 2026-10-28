import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/metrics/domain/weekly_done_series.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// "Dias cumpridos por semana": one bar per week (oldest first), its height
/// relative to 7, the value above and the week's Monday ("dd/MM") below.
///
/// Plain widgets rather than fl_chart, so each bar is its own semantics node.
class WeeklyDoneChartCard extends StatelessWidget {
  const new({required this.weeks, super.key});

  final List<WeekDone> weeks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.habitDetailChartTitle,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final week in weeks)
                  Expanded(child: WeeklyDoneBar(week: week)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One week of the chart, read as "Semana de 13/10: 5 dias cumpridos" (or
/// "… antes do início" for a week before the start date, which has no bar).
class WeeklyDoneBar extends StatelessWidget {
  const new({required this.week, super.key});

  final WeekDone week;

  /// The height of a bar for 7 done days.
  static const double trackHeight = 96;

  static const double _barWidth = 20;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final date = weekLabel(l10n, week.monday);
    final valueStyle = textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );

    return Semantics(
      container: true,
      label: week.beforeStart
          ? l10n.habitDetailBarBeforeStart(date)
          : l10n.habitDetailBarSemantics(date, week.done),
      excludeSemantics: true,
      child: Column(
        children: [
          // The value keeps its line before the start, so labels align.
          Text(week.beforeStart ? '' : '${week.done}', style: valueStyle),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            height: trackHeight,
            width: _barWidth,
            child: week.beforeStart
                ? null
                : Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: (week.done / 7).clamp(0, 1),
                      widthFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: week.complete
                              ? colors.primary
                              : colors.barSoft,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              date,
              style: textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
