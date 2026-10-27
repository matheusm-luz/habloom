import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/today_board.dart';
import 'package:habloom/features/habits/presentation/widgets/at_risk_notice.dart';
import 'package:habloom/features/habits/presentation/widgets/check_toggle.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';
import 'package:habloom/features/habits/presentation/widgets/streak_label.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// A habit in "Seus hábitos": icon tile, name, streak label, the check
/// circle and, while the streak is at risk, the at-risk notice.
///
/// Tapping the circle toggles today's check-in ([onToggle]); tapping the
/// rest of the card opens the habit ([onTap]). A long press starts dragging
/// it inside the enclosing `SliverReorderableList` (at [index]).
///
/// Screen readers get two nodes: the card (a button that opens the habit,
/// with "Mover para cima" / "Mover para baixo" actions instead of dragging)
/// and the check circle (a toggle with its own label and state).
class HabitCard extends StatelessWidget {
  const new({
    required this.todayHabit,
    required this.index,
    required this.onTap,
    required this.onToggle,
    this.onMoveUp,
    this.onMoveDown,
    super.key,
  });

  final TodayHabit todayHabit;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  /// Null for the first card.
  final VoidCallback? onMoveUp;

  /// Null for the last card.
  final VoidCallback? onMoveDown;

  Habit get habit => todayHabit.habit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final streak = todayHabit.streak;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ReorderableDelayedDragStartListener(
        index: index,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            // The card's own semantics node below carries the tap.
            excludeFromSemantics: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: MergeSemantics(
                          child: Semantics(
                            button: true,
                            onTap: onTap,
                            customSemanticsActions: {
                              CustomSemanticsAction(label: l10n.habitMoveUp):
                                  ?onMoveUp,
                              CustomSemanticsAction(label: l10n.habitMoveDown):
                                  ?onMoveDown,
                            },
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: AppSizes.minTouchTarget,
                              ),
                              child: Row(
                                children: [
                                  HabitIconTile(icon: habit.icon),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          habit.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodyLarge?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        StreakLabel(streak: streak.streak),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      CheckToggle(
                        checked: todayHabit.doneToday,
                        habitName: habit.name,
                        onToggle: onToggle,
                      ),
                    ],
                  ),
                  if (streak.missesLeft case final missesLeft?) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AtRiskNotice(streak: streak.streak, missesLeft: missesLeft),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
