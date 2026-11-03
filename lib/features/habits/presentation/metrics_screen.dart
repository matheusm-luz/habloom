import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/features/habits/application/habit_actions.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/metrics_board.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_chart_card.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_habit_list_card.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_header.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_insight_card.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_period_selector.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_summary_tiles.dart';
import 'package:habloom/features/habits/presentation/widgets/today_empty_state.dart';
// The Metrics state; another feature's `application/` and `domain/` are
// allowed (AGENTS.md rule 4).
import 'package:habloom/features/metrics/application/metrics_providers.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The Metrics tab: the period selector, the summary tiles, the overall
/// line chart, each active habit's rate and the "Ponto de atenção" insight.
///
/// The screen lives in `habits/presentation` because it reuses the habit
/// widgets; its logic is in `metrics/domain`, `habits/domain/metrics_board`
/// and `metrics/application`.
class MetricsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<MetricsScreen> createState() => _MetricsScreenState();
}

class _MetricsScreenState extends ConsumerState<MetricsScreen> {
  /// The tab's own messenger, as on Today and the Agenda.
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  static const _noticeDuration = Duration(seconds: 3);

  void _openNew() => unawaited(context.push(AppRoutes.metricsNewHabit));

  /// Opens the habit's detail in the Metrics branch. Archiving it from there
  /// (through Edit) comes back as [HabitFormResult.archived].
  Future<void> _openDetail(Habit habit) async {
    final result = await context.push<HabitFormResult>(
      AppRoutes.metricsHabitDetail(habit.id),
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

  @override
  Widget build(BuildContext context) {
    // The previous value stays while the board refreshes, so no flicker; no
    // spinner before the first one (a local read).
    final board = ref.watch(metricsBoardProvider).value;

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        body: SafeArea(
          child: board == null
              ? const SizedBox.shrink()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  children: _content(board),
                ),
        ),
      ),
    );
  }

  List<Widget> _content(MetricsBoard board) {
    final summary = board.summary;
    final insight = board.insight;
    return [
      const MetricsHeader(),
      const SizedBox(height: AppSpacing.lg),
      if (!board.hasHabits)
        TodayEmptyState(kind: TodayEmptyKind.noHabits, onCreate: _openNew)
      else ...[
        MetricsPeriodSelector(
          selected: board.period,
          onSelected: ref.read(metricsPeriodControllerProvider.notifier).select,
        ),
        const SizedBox(height: AppSpacing.lg),
        MetricsSummaryTiles(
          percent: summary.percent,
          trend: summary.trend,
          checkIns: summary.checkIns,
          period: board.period,
        ),
        const SizedBox(height: AppSpacing.lg),
        MetricsChartCard(period: board.period, points: summary.points),
        const SizedBox(height: AppSpacing.lg),
        MetricsHabitListCard(
          rows: board.rows,
          onOpen: (habit) => unawaited(_openDetail(habit)),
        ),
        if (insight != null) ...[
          const SizedBox(height: AppSpacing.lg),
          MetricsInsightCard(
            habitName: insight.habit.name,
            weekday: insight.weekday,
            hasReminder: insight.habit.reminderTime != null,
          ),
        ],
      ],
    ];
  }
}
