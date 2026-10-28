import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/core/time/local_date.dart';
// The Agenda's state and garden values, and the check-ins it edits; another
// feature's `application/` and `domain/` are allowed (AGENTS.md rule 4).
import 'package:habloom/features/agenda/application/agenda_providers.dart';
import 'package:habloom/features/agenda/domain/agenda_page.dart';
import 'package:habloom/features/checkins/application/check_in_actions.dart';
import 'package:habloom/features/checkins/domain/check_in_window.dart';
import 'package:habloom/features/habits/application/habit_actions.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/day_details_card.dart';
import 'package:habloom/features/habits/presentation/widgets/flowered_days_banner.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_calendar_card.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_header.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_legend.dart';
import 'package:habloom/features/habits/presentation/widgets/today_empty_state.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The Agenda tab: the month as a garden (header with month navigation,
/// calendar, legend), the selected day's habits, where recent days are
/// toggled, and the flowered-days banner.
///
/// The screen lives in `habits/presentation` because it reuses the habit
/// widgets; its logic is in `agenda/domain` and `agenda/application`.
class AgendaScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends ConsumerState<AgendaScreen> {
  /// The Agenda's own messenger, as on Today.
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  static const _noticeDuration = Duration(seconds: 3);

  void _openNew() => unawaited(context.push(AppRoutes.agendaNewHabit));

  /// Opens the habit's detail in the Agenda branch. Archiving it from there
  /// (through Edit) comes back as [HabitFormResult.archived].
  Future<void> _openDetail(Habit habit) async {
    final result = await context.push<HabitFormResult>(
      AppRoutes.agendaHabitDetail(habit.id),
    );
    if (result == HabitFormResult.archived && mounted) {
      _showArchivedNotice(habit.id);
    }
  }

  /// "Hábito arquivado" with "Desfazer", as on Today.
  void _showArchivedNotice(String habitId) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(habitActionsProvider.notifier);
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.habitArchivedSnackbar),
          duration: _noticeDuration,
          // Kept only for screen reader users, who need time to reach
          // "Desfazer".
          persist: MediaQuery.accessibleNavigationOf(context),
          showCloseIcon: true,
          action: SnackBarAction(
            label: l10n.commonUndo,
            onPressed: () => unawaited(actions.restore(habitId)),
          ),
        ),
      );
  }

  /// Toggles [habit] on [date] (the `CheckToggle` gave the haptic). A tap
  /// that crossed midnight out of the window is ignored.
  Future<void> _toggle(Habit habit, LocalDate date) async {
    try {
      await ref.read(checkInActionsProvider.notifier).toggle(habit, date);
    } on CheckInNotEditableException {
      // The next emission shows the row as read-only.
    }
  }

  @override
  Widget build(BuildContext context) {
    // The previous value stays while the page refreshes, so no flicker; no
    // spinner before the first one (a local read).
    final page = ref.watch(agendaPageProvider).value;

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        body: SafeArea(
          child: page == null
              ? const SizedBox.shrink()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  children: _content(page),
                ),
        ),
      ),
    );
  }

  List<Widget> _content(AgendaPage page) {
    final view = ref.read(agendaViewControllerProvider.notifier);
    final selected = page.selected;
    return [
      GardenHeader(
        month: page.month,
        canShowPrevious: page.canShowPrevious,
        canShowNext: page.canShowNext,
        onPrevious: () => view.show(page.month.plusMonths(-1)),
        onNext: () => view.show(page.month.plusMonths(1)),
      ),
      const SizedBox(height: AppSpacing.lg),
      GardenCalendarCard(
        cells: page.cells,
        selected: selected?.day.date,
        onSelect: view.select,
      ),
      const SizedBox(height: AppSpacing.md),
      const GardenLegend(),
      const SizedBox(height: AppSpacing.lg),
      if (!page.hasHabits)
        TodayEmptyState(kind: TodayEmptyKind.noHabits, onCreate: _openNew)
      else ...[
        DayDetailsCard(
          details: selected,
          onToggle: (habit) => unawaited(_toggle(habit, selected!.day.date)),
          onOpen: (habit) => unawaited(_openDetail(habit)),
        ),
        const SizedBox(height: AppSpacing.lg),
        FloweredDaysBanner(count: page.floweredDays, month: page.month),
      ],
    ];
  }
}
