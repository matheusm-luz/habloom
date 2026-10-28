import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/features/habits/presentation/widgets/stat_tiles.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The three Metrics tiles: "média geral" (emphasised), the trend in points
/// against the previous period, and the check-ins of the period.
class MetricsSummaryTiles extends StatelessWidget {
  const new({
    required this.percent,
    required this.trend,
    required this.checkIns,
    required this.period,
    super.key,
  });

  /// The period's rate; `null` shows "—".
  final int? percent;

  /// Points against the previous period; `null` shows "—".
  final int? trend;

  final int checkIns;
  final MetricsPeriod period;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final average = switch (percent) {
      final value? => l10n.habitDetailStatPercent(value),
      null => l10n.habitDetailStatEmpty,
    };
    final (trendValue, trendSemantics) = switch (trend) {
      null => (l10n.habitDetailStatEmpty, l10n.metricsTrendSemanticsEmpty),
      final points => (
        switch (points) {
          > 0 => l10n.metricsTrendUp(points),
          < 0 => l10n.metricsTrendDown(-points),
          _ => l10n.metricsTrendFlat,
        },
        l10n.metricsTrendSemantics(
          l10n.metricsTrendChange(switch (points) {
            > 0 => 'up',
            < 0 => 'down',
            _ => 'flat',
          }, points.abs()),
          l10n.metricsTrendComparedTo(period.name),
        ),
      ),
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: StatTile(
              value: average,
              label: l10n.metricsAverageLabel,
              emphasized: true,
              semanticsLabel: l10n.metricsAverageSemantics(average),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: StatTile(
              value: trendValue,
              label: l10n.metricsTrendLabel(period.name),
              semanticsLabel: trendSemantics,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: StatTile(
              value: '$checkIns',
              label: l10n.metricsCheckInsLabel(checkIns),
              semanticsLabel: l10n.metricsCheckInsSemantics(checkIns),
            ),
          ),
        ],
      ),
    );
  }
}
