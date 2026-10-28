import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
// The Agenda's garden values; another feature's `domain/` is allowed
// (AGENTS.md rule 4).
import 'package:habloom/features/agenda/domain/agenda_page.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/habits/presentation/widgets/check_toggle.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The selected date's habits: title ("Hoje, 15 de outubro" or "Quarta, 14
/// de outubro"), the "3 de 5" / "2 programados" count, the hint when a row
/// can be toggled, and one [DayDetailsRow] per habit. With no [details]
/// (another month just opened) it invites the user to tap a day.
class DayDetailsCard extends StatelessWidget {
  const new({
    required this.details,
    required this.onToggle,
    required this.onOpen,
    super.key,
  });

  final DayDetails? details;
  final ValueChanged<Habit> onToggle;
  final ValueChanged<Habit> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodyMedium?.copyWith(
      color: colors.textSecondary,
    );
    final details = this.details;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: details == null
            ? Text(l10n.agendaSelectDayHint, style: secondary)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            _title(l10n, details.day),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (_count(l10n, details.day) case final count?)
                        Text(
                          count,
                          style: textTheme.titleSmall?.copyWith(
                            color: colors.primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  if (details.hasEditableRows) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.agendaTapCircleHint,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  if (details.rows.isEmpty)
                    Text(l10n.agendaNoHabitsOnDay, style: secondary)
                  else
                    for (final row in details.rows)
                      DayDetailsRow(
                        key: ValueKey(row.habit.id),
                        row: row,
                        onToggle: () => onToggle(row.habit),
                        onOpen: () => onOpen(row.habit),
                      ),
                ],
              ),
      ),
    );
  }

  /// "Hoje, 15 de outubro" for today, otherwise "Quarta, 14 de outubro".
  static String _title(AppLocalizations l10n, GardenDay day) => day.isToday
      ? l10n.agendaToday(dayMonth(l10n, day.date))
      : longDate(l10n, day.date);

  /// "3 de 5", "2 programados" for a future date, or nothing with no habit.
  static String? _count(AppLocalizations l10n, GardenDay day) {
    final progress = day.progress;
    if (progress.total == 0) return null;
    if (day.isFuture) return l10n.agendaDayScheduled(progress.total);
    return l10n.agendaDayCount(progress.done, progress.total);
  }
}

/// A habit on the selected date: icon, name ("Arquivado" under it when
/// archived; muted when missed) and its circle. The name area opens the
/// habit; the circle is a [CheckToggle] when editable, else a read-only
/// [CheckCircle] announced as "Ler: cumprido" (decorative on future dates).
class DayDetailsRow extends StatelessWidget {
  const new({
    required this.row,
    required this.onToggle,
    required this.onOpen,
    super.key,
  });

  final AgendaRow row;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final habit = row.habit;
    final done = row.state == AgendaRowState.done;

    final Widget circle;
    if (row.editable) {
      circle = CheckToggle(
        checked: done,
        habitName: habit.name,
        onToggle: onToggle,
      );
    } else if (row.state == AgendaRowState.scheduled) {
      circle = const ExcludeSemantics(
        child: SizedBox.square(
          dimension: AppSizes.minTouchTarget,
          child: Center(child: CheckCircle(checked: false, muted: true)),
        ),
      );
    } else {
      circle = Semantics(
        container: true,
        label: l10n.agendaRowStateLabel(
          habit.name,
          l10n.habitDetailCellState(row.state.name),
        ),
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: AppSizes.minTouchTarget,
          child: Center(child: CheckCircle(checked: done)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onOpen,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minTouchTarget,
                ),
                child: Row(
                  children: [
                    HabitIconTile(icon: habit.icon, muted: habit.isArchived),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            habit.name,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: row.state == AgendaRowState.missed
                                  ? colors.textSecondary
                                  : colors.textPrimary,
                            ),
                          ),
                          if (habit.isArchived)
                            Text(
                              l10n.habitDetailArchived,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          circle,
        ],
      ),
    );
  }
}
