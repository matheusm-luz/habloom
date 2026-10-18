import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// A collapsible list at the end of Today ("Outros dias (n)",
/// "Arquivados (n)"). Its rows open the habit and cannot be dragged.
class HabitSection extends StatelessWidget {
  const new({
    required this.title,
    required this.habits,
    required this.expanded,
    required this.onToggle,
    required this.onTapHabit,
    this.showSchedule = false,
    this.muted = false,
    super.key,
  });

  final String title;
  final List<Habit> habits;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<Habit> onTapHabit;

  /// Shows each habit's schedule summary ("Seg, Qua, Sex").
  final bool showSchedule;

  /// Archived style: muted icon tiles and secondary text.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: expanded,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Icon(
                      expanded
                          ? LucideIcons.chevronUp
                          : LucideIcons.chevronDown,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (expanded)
          for (final habit in habits)
            _SectionRow(
              habit: habit,
              showSchedule: showSchedule,
              muted: muted,
              onTap: () => onTapHabit(habit),
            ),
      ],
    );
  }
}

class _SectionRow extends StatelessWidget {
  const new({
    required this.habit,
    required this.showSchedule,
    required this.muted,
    required this.onTap,
  });

  final Habit habit;
  final bool showSchedule;
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                HabitIconTile(icon: habit.icon, muted: muted),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: muted ? colors.textSecondary : null,
                        ),
                      ),
                      if (showSchedule)
                        Text(
                          scheduleSummary(habit.schedule, l10n),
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
    );
  }
}
