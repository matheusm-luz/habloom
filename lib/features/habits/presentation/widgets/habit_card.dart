import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// A habit in "Seus hábitos": icon tile and name. Tapping opens the habit;
/// a long press starts dragging it inside the enclosing
/// `SliverReorderableList` (at [index]). Screen readers get "Mover para
/// cima" / "Mover para baixo" actions instead of dragging.
class HabitCard extends StatelessWidget {
  const new({
    required this.habit,
    required this.index,
    required this.onTap,
    this.onMoveUp,
    this.onMoveDown,
    super.key,
  });

  final Habit habit;
  final int index;
  final VoidCallback onTap;

  /// Null for the first card.
  final VoidCallback? onMoveUp;

  /// Null for the last card.
  final VoidCallback? onMoveDown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ReorderableDelayedDragStartListener(
        index: index,
        child: MergeSemantics(
          child: Semantics(
            button: true,
            customSemanticsActions: {
              CustomSemanticsAction(label: l10n.habitMoveUp): ?onMoveUp,
              CustomSemanticsAction(label: l10n.habitMoveDown): ?onMoveDown,
            },
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      HabitIconTile(icon: habit.icon),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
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
