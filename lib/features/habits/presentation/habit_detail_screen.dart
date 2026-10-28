import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/time/local_date.dart';
// The detail edits past check-ins; another feature's `application/` and
// `domain/` are allowed (AGENTS.md rule 4).
import 'package:habloom/features/checkins/application/check_in_actions.dart';
import 'package:habloom/features/checkins/domain/check_in_window.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_detail.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/habits/presentation/widgets/at_risk_notice.dart';
import 'package:habloom/features/habits/presentation/widgets/detail_streak_card.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';
import 'package:habloom/features/habits/presentation/widgets/recent_weeks_grid_card.dart';
import 'package:habloom/features/habits/presentation/widgets/shield_card.dart';
import 'package:habloom/features/habits/presentation/widgets/stat_tiles.dart';
import 'package:habloom/features/habits/presentation/widgets/weekly_done_chart_card.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Habit detail: header, streak, at-risk notice, shield, stats, the last 6
/// weeks (where past days are toggled) and the weekly chart.
///
/// Leaves when the habit is gone (deleted, or a stale route), and pops with
/// the Edit result when the habit is archived or deleted from there, so the
/// opener can show its notice.
class HabitDetailScreen extends ConsumerStatefulWidget {
  const new({required this.habitId, super.key});

  final String habitId;

  @override
  ConsumerState<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends ConsumerState<HabitDetailScreen> {
  /// Set once the screen starts leaving, so the Edit result and the habit's
  /// `null` emission arriving together pop it only once.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(habitDetailProvider(widget.habitId), (_, next) {
      if (next case AsyncData(value: null)) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _leaveIfGone());
      }
    }, fireImmediately: true);
  }

  /// Leaves once the habit is gone, unless Edit is still on top: then its
  /// result does it.
  void _leaveIfGone() {
    if (!mounted) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _leave();
  }

  void _leave([HabitFormResult? result]) {
    if (_leaving || !mounted) return;
    _leaving = true;
    if (context.canPop()) {
      context.pop(result);
    } else {
      context.go(AppRoutes.today);
    }
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.today);
    }
  }

  Future<void> _openEdit() async {
    // Under this detail's own path, so Edit stays in the tab's branch
    // (`/today/...` or `/agenda/...`).
    final result = await context.push<HabitFormResult>(
      '${GoRouterState.of(context).matchedLocation}/edit',
    );
    if (result == HabitFormResult.archived ||
        result == HabitFormResult.deleted) {
      _leave(result);
    }
  }

  /// Toggles [date]; the clock is read at tap time, so a cell that left the
  /// window since the last frame is ignored.
  Future<void> _toggle(Habit habit, LocalDate date) async {
    unawaited(HapticFeedback.lightImpact());
    try {
      await ref.read(checkInActionsProvider.notifier).toggle(habit, date);
    } on CheckInNotEditableException {
      // The rebuilt grid already shows the new window.
    }
  }

  @override
  Widget build(BuildContext context) {
    // The previous value stays while the detail refreshes, so no flicker. A
    // local read: show nothing (not a spinner) until the first value.
    final detail = ref.watch(habitDetailProvider(widget.habitId)).value;
    if (detail == null) return const Scaffold(body: SizedBox.shrink());

    final streak = detail.streak;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            _TopBar(onBack: _back, onEdit: () => unawaited(_openEdit())),
            const SizedBox(height: AppSpacing.xl),
            _Header(detail: detail),
            const SizedBox(height: AppSpacing.xl),
            DetailStreakCard(streak: streak.streak, best: streak.best),
            if (streak.missesLeft case final missesLeft?) ...[
              const SizedBox(height: AppSpacing.md),
              AtRiskNotice(streak: streak.streak, missesLeft: missesLeft),
            ],
            const SizedBox(height: AppSpacing.md),
            ShieldCard(streak: streak.streak),
            const SizedBox(height: AppSpacing.md),
            StatTiles(stats: detail.stats),
            const SizedBox(height: AppSpacing.md),
            RecentWeeksGridCard(
              cells: detail.grid,
              editableDates: detail.editableDates,
              onToggle: (date) => unawaited(_toggle(detail.habit, date)),
            ),
            const SizedBox(height: AppSpacing.md),
            WeeklyDoneChartCard(weeks: detail.weeks),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const new({required this.onBack, required this.onEdit});

  final VoidCallback onBack;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    return Row(
      children: [
        IconButton.outlined(
          onPressed: onBack,
          style: IconButton.styleFrom(
            backgroundColor: colors.surface,
            side: BorderSide(color: colors.outline),
            shape: shape,
          ),
          icon: Icon(
            LucideIcons.arrowLeft,
            semanticLabel: l10n.habitDetailBack,
          ),
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: onEdit,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, AppSizes.minTouchTarget),
            backgroundColor: colors.surface,
            foregroundColor: colors.textPrimary,
            side: BorderSide(color: colors.outline),
            shape: shape,
          ),
          icon: const Icon(LucideIcons.pencil, size: 18),
          label: Text(l10n.habitDetailEdit),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const new({required this.detail});

  final HabitDetail detail;

  static const double _tileSize = 56;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final habit = detail.habit;
    final secondary = textTheme.bodyMedium?.copyWith(
      color: colors.textSecondary,
    );
    return Row(
      children: [
        HabitIconTile(
          icon: habit.icon,
          muted: habit.isArchived,
          size: _tileSize,
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  habit.name,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(scheduleSummary(habit.schedule, l10n), style: secondary),
              if (habit.isArchived)
                Text(
                  l10n.habitDetailArchived,
                  style: secondary?.copyWith(fontWeight: FontWeight.w700),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
