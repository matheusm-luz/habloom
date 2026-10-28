import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_chart_painter.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:habloom/features/metrics/domain/metrics_summary.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// "Desempenho geral": the period's rate per bucket as a line chart, with
/// the no-data message when no bucket has a point.
class MetricsChartCard extends StatelessWidget {
  const new({required this.period, required this.points, super.key});

  final MetricsPeriod period;

  /// One point per bucket, oldest first.
  final List<MetricsPoint> points;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final hasData = points.any((p) => p.percent != null);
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
                l10n.metricsChartTitle,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.metricsChartCaption,
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            MetricsLineChart(period: period, points: points),
            if (!hasData) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.metricsChartEmpty,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The chart itself and its point labels, read as one summary, e.g.
/// "Desempenho geral, semana: Sex 20%, Sáb 60%, Dom sem dados, …".
class MetricsLineChart extends StatelessWidget {
  const new({required this.period, required this.points, super.key});

  final MetricsPeriod period;
  final List<MetricsPoint> points;

  /// The height of the drawing, labels excluded.
  static const double chartHeight = 150;

  static const double _labelsHeight = 18;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final labels = [
      for (final point in points) metricsPointLabel(l10n, period, point.bucket),
    ];
    final percents = [for (final point in points) point.percent];
    final summary = l10n.metricsChartSemantics(
      l10n.metricsPeriodName(period.name),
      [
        for (var i = 0; i < points.length; i++)
          switch (percents[i]) {
            final percent? => l10n.metricsChartPoint(labels[i], percent),
            null => l10n.metricsChartPointEmpty(labels[i]),
          },
      ].join(', '),
    );
    final labelStyle = textTheme.labelSmall?.copyWith(
      color: colors.textSecondary,
    );

    return Semantics(
      container: true,
      label: summary,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, chartHeight);
          // Each label is centred under its point, as wide as the step
          // between points.
          final xs = ChartGeometry.pointXs(points.length, size.width);
          final slot = points.length < 2 ? size.width : xs[1] - xs[0];
          return Column(
            children: [
              CustomPaint(
                size: size,
                painter: MetricsChartPainter(
                  percents: percents,
                  style: MetricsChartStyle(
                    guide: colors.gardenSoil,
                    baseline: colors.outlineStrong,
                    area: colors.primarySoft,
                    line: colors.primary,
                    dotFill: colors.surface,
                    labelStyle: labelStyle ?? const TextStyle(),
                    fullLabel: l10n.habitDetailStatPercent(100),
                    halfLabel: l10n.habitDetailStatPercent(50),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                height: _labelsHeight,
                width: size.width,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < labels.length; i++)
                      Positioned(
                        left: xs[i] - slot / 2,
                        width: slot,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(labels[i], style: labelStyle),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
