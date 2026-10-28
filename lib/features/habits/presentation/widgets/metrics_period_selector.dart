import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The "Semana / Mês / Ano" segmented control, announced as a tab bar
/// ("Período") with one tab per period and the selected one marked.
class MetricsPeriodSelector extends StatelessWidget {
  const new({required this.selected, required this.onSelected, super.key});

  final MetricsPeriod selected;
  final ValueChanged<MetricsPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    return Semantics(
      role: SemanticsRole.tabBar,
      label: l10n.metricsPeriodSelectorLabel,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Row(
            children: [
              for (final period in MetricsPeriod.values)
                Expanded(
                  child: MetricsPeriodSegment(
                    label: l10n.metricsPeriodTab(period.name),
                    selected: period == selected,
                    onTap: () => onSelected(period),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tab of [MetricsPeriodSelector], at least 48 dp tall.
class MetricsPeriodSegment extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// The inner radius, so the segment follows the track's corners.
  static const double _radius = AppRadius.md - AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    final radius = BorderRadius.circular(_radius);
    return Semantics(
      role: SemanticsRole.tab,
      selected: selected,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? colors.surface : null,
            borderRadius: radius,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: colors.outlineStrong,
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget,
              ),
              child: Center(
                heightFactor: 1,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: selected ? colors.textPrimary : colors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
