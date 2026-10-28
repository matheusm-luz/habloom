import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
// Today records check-ins; another feature's `application/` is allowed
// (AGENTS.md rule 4).
import 'package:habloom/features/checkins/application/check_in_actions.dart';
import 'package:habloom/features/habits/application/habit_actions.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/today_board.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/daily_progress_card.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_card.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_section.dart';
import 'package:habloom/features/habits/presentation/widgets/today_empty_state.dart';
import 'package:habloom/features/habits/presentation/widgets/today_header.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The Today tab: header, the habits scheduled today with their check
/// circle and streak (drag to reorder), empty states, the collapsible
/// "Outros dias" and "Arquivados" sections, and the + button.
class TodayScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  bool _otherDaysExpanded = false;
  bool _archivedExpanded = false;

  /// "Seus hábitos" in its new order right after a drop, until the database
  /// emits it, so the dropped card does not jump back for a frame.
  List<TodayHabit>? _droppedOrder;

  /// Today's own messenger, so its notices float above Today's + button
  /// instead of covering it.
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  static const _noticeDuration = Duration(seconds: 3);

  void _openNew() => unawaited(context.push(AppRoutes.newHabit));

  /// Opens the habit's detail. Archiving it from there (through Edit) comes
  /// back as [HabitFormResult.archived].
  Future<void> _openDetail(Habit habit) async {
    final result = await context.push<HabitFormResult>(
      AppRoutes.habitDetail(habit.id),
    );
    if (result == HabitFormResult.archived && mounted) {
      _showArchivedNotice(habit.id);
    }
  }

  /// "Hábito arquivado" with "Desfazer" and a close button. It closes after
  /// 3 seconds, or stays until closed while a screen reader is in use.
  void _showArchivedNotice(String habitId) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(habitActionsProvider.notifier);
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.habitArchivedSnackbar),
          duration: _noticeDuration,
          // A snackbar with an action persists by default. Keep it only
          // for screen reader users, who need time to reach "Desfazer".
          persist: MediaQuery.accessibleNavigationOf(context),
          showCloseIcon: true,
          action: SnackBarAction(
            label: l10n.commonUndo,
            onPressed: () => unawaited(actions.restore(habitId)),
          ),
        ),
      );
  }

  /// [to] is the slot index before the habit is removed (the convention of
  /// `reorderWithinVisible`).
  void _reorder(List<TodayHabit> scheduled, int from, int to) {
    final target = to > from ? to - 1 : to;
    if (target == from) return;
    setState(() {
      _droppedOrder = [...scheduled]
        ..removeAt(from)
        ..insert(target, scheduled[from]);
    });
    unawaited(ref.read(habitActionsProvider.notifier).reorderToday(from, to));
  }

  void _toggle(Habit habit) =>
      unawaited(ref.read(checkInActionsProvider.notifier).toggleToday(habit));

  @override
  Widget build(BuildContext context) {
    ref.listen(todayBoardProvider, (_, next) {
      if (next is AsyncData && _droppedOrder != null) {
        setState(() => _droppedOrder = null);
      }
    });
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    // The previous value stays while the board refreshes, so no flicker.
    final board = ref.watch(todayBoardProvider).value;

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                sliver: SliverToBoxAdapter(child: TodayHeader()),
              ),
              if (board != null) ..._content(l10n, board),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  // Room for the + button.
                  AppSpacing.xxxl * 2,
                ),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    l10n.todayFooter,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _openNew,
          child: Icon(LucideIcons.plus, semanticLabel: l10n.todayAddHabit),
        ),
      ),
    );
  }

  List<Widget> _content(AppLocalizations l10n, TodayBoard board) {
    final textTheme = Theme.of(context).textTheme;
    final colors = context.habloomColors;
    final sections = board.sections;
    final scheduled = _droppedOrder ?? board.scheduled;
    Widget padded(Widget sliver) => SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      sliver: sliver,
    );
    Widget box(Widget child) => padded(SliverToBoxAdapter(child: child));

    return [
      if (!sections.hasActive)
        box(TodayEmptyState(kind: TodayEmptyKind.noHabits, onCreate: _openNew))
      else ...[
        if (board.scheduled.isNotEmpty)
          box(
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: DailyProgressCard(progress: board.progress),
            ),
          ),
        box(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.todayHabitsTitle,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (scheduled.isNotEmpty)
                  Flexible(
                    child: Text(
                      l10n.todayCheckHint,
                      textAlign: TextAlign.end,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (scheduled.isEmpty)
          box(const TodayEmptyState(kind: TodayEmptyKind.freeDay))
        else
          padded(
            SliverReorderableList(
              itemCount: scheduled.length,
              // onReorderItem gives the final index; _reorder and the domain
              // use the onReorder convention (index before removal).
              onReorderItem: (from, target) => _reorder(
                scheduled,
                from,
                target > from ? target + 1 : target,
              ),
              proxyDecorator: _dragProxy,
              itemBuilder: (context, index) {
                final item = scheduled[index];
                final habit = item.habit;
                return HabitCard(
                  key: ValueKey(habit.id),
                  todayHabit: item,
                  index: index,
                  onTap: () => unawaited(_openDetail(habit)),
                  onToggle: () => _toggle(habit),
                  onMoveUp: index > 0
                      ? () => _reorder(scheduled, index, index - 1)
                      : null,
                  onMoveDown: index < scheduled.length - 1
                      ? () => _reorder(scheduled, index, index + 2)
                      : null,
                );
              },
            ),
          ),
      ],
      if (sections.otherDays.isNotEmpty)
        box(
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: HabitSection(
              title: l10n.todayOtherDays(sections.otherDays.length),
              habits: sections.otherDays,
              expanded: _otherDaysExpanded,
              onToggle: () =>
                  setState(() => _otherDaysExpanded = !_otherDaysExpanded),
              onTapHabit: (habit) => unawaited(_openDetail(habit)),
              showSchedule: true,
            ),
          ),
        ),
      if (sections.archived.isNotEmpty)
        box(
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: HabitSection(
              title: l10n.todayArchived(sections.archived.length),
              habits: sections.archived,
              expanded: _archivedExpanded,
              onToggle: () =>
                  setState(() => _archivedExpanded = !_archivedExpanded),
              onTapHabit: (habit) => unawaited(_openDetail(habit)),
              muted: true,
            ),
          ),
        ),
    ];
  }

  /// Lifts the dragged card.
  static Widget _dragProxy(Widget child, int index, Animation<double> anim) =>
      AnimatedBuilder(
        animation: anim,
        builder: (context, child) => Material(
          type: MaterialType.transparency,
          elevation: lerpDouble(0, 6, Curves.easeInOut.transform(anim.value))!,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: child,
        ),
        child: child,
      );
}
