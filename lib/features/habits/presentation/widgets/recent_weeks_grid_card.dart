import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/metrics/domain/recent_weeks_grid.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// "Últimas 6 semanas": a weekday header (S T Q Q S S D), one row per week
/// with the current week last, and the legend.
///
/// Cells in [editableDates] are buttons that call [onToggle] with their
/// date. Each column is one full-width, 48 dp tall target with no gaps; the
/// colored square sits inset inside it.
class RecentWeeksGridCard extends StatelessWidget {
  const new({
    required this.cells,
    required this.editableDates,
    required this.onToggle,
    super.key,
  });

  /// Rows of 7, Monday first.
  final List<DayCell> cells;
  final Set<LocalDate> editableDates;
  final ValueChanged<LocalDate> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final letterStyle = textTheme.labelMedium?.copyWith(
      color: colors.textSecondary,
      fontWeight: FontWeight.w600,
    );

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
                l10n.habitDetailGridTitle,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var day = DateTime.monday; day <= DateTime.sunday; day++)
                    Expanded(
                      child: Text(
                        weekdayLetter(l10n, day),
                        textAlign: TextAlign.center,
                        style: letterStyle,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (var row = 0; row < cells.length ~/ 7; row++)
              Row(
                children: [
                  for (final cell in cells.skip(row * 7).take(7))
                    Expanded(
                      child: RecentWeeksGridCell(
                        cell: cell,
                        editable: editableDates.contains(cell.date),
                        onToggle: onToggle,
                      ),
                    ),
                ],
              ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.sm,
              children: [
                _LegendEntry(
                  state: DayCellState.done,
                  label: l10n.habitDetailLegendDone,
                ),
                _LegendEntry(
                  state: DayCellState.missed,
                  label: l10n.habitDetailLegendMissed,
                ),
                _LegendEntry(
                  state: DayCellState.notScheduled,
                  label: l10n.habitDetailLegendNotScheduled,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One day of the grid: a 48 dp tall target with the colored square inset,
/// labelled "Quarta, 15 de outubro: cumprido".
class RecentWeeksGridCell extends StatelessWidget {
  const new({
    required this.cell,
    required this.editable,
    required this.onToggle,
    super.key,
  });

  final DayCell cell;
  final bool editable;
  final ValueChanged<LocalDate> onToggle;

  static const double _inset = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = l10n.habitDetailCellLabel(
      longDate(l10n, cell.date),
      l10n.habitDetailCellState(cell.state.name),
    );
    final square = Padding(
      padding: const EdgeInsets.all(_inset),
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: _CellSwatch(state: cell.state, isToday: cell.isToday),
        ),
      ),
    );

    return Semantics(
      container: true,
      label: label,
      button: editable,
      hint: editable
          ? (cell.state == DayCellState.done
                ? l10n.habitDetailCellUnmarkHint
                : l10n.habitDetailCellMarkHint)
          : null,
      onTap: editable ? () => onToggle(cell.date) : null,
      excludeSemantics: true,
      child: SizedBox(
        height: AppSizes.minTouchTarget,
        child: editable
            ? InkResponse(
                onTap: () => onToggle(cell.date),
                containedInkWell: true,
                highlightShape: BoxShape.rectangle,
                excludeFromSemantics: true,
                child: square,
              )
            : square,
      ),
    );
  }
}

/// The colored square of a day state; today adds a 2 dp outline.
class _CellSwatch extends StatelessWidget {
  const new({required this.state, this.isToday = false});

  final DayCellState state;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: switch (state) {
          DayCellState.done => colors.primary,
          DayCellState.missed => colors.surfaceMuted,
          DayCellState.pending || DayCellState.notScheduled => colors.surface,
        },
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: isToday
            ? Border.all(color: colors.textPrimary, width: 2)
            : state == DayCellState.notScheduled
            ? Border.all(color: colors.outlineStrong)
            : null,
      ),
    );
  }
}

class _LegendEntry extends StatelessWidget {
  const new({required this.state, required this.label});

  final DayCellState state;
  final String label;

  static const double _swatchSize = 14;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: _swatchSize,
          child: _CellSwatch(state: state),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}
