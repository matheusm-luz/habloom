import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/time/local_date.dart';
// The Agenda's garden values; another feature's `domain/` is allowed
// (AGENTS.md rule 4).
import 'package:habloom/features/agenda/domain/agenda_page.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The garden calendar of a month: a weekday header (S T Q Q S S D) and one
/// row of 7 columns per week, with empty slots outside the month.
class GardenCalendarCard extends StatelessWidget {
  const new({
    required this.cells,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  /// Rows of 7, Monday first; `null` outside the month.
  final List<GardenDay?> cells;
  final LocalDate? selected;
  final ValueChanged<LocalDate> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final letterStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: context.habloomColors.textSecondary,
      fontWeight: FontWeight.w600,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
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
                      child: cell == null
                          ? const SizedBox(height: GardenDayCell.height)
                          : GardenDayCell(
                              day: cell,
                              selected: cell.date == selected,
                              onTap: onSelect,
                            ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
