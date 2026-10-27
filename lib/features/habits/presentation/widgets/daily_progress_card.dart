import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/widgets/progress_ring.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/presentation/widgets/day_complete_celebration.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// Today's progress: a ring with "feitos/total", a headline and a subline,
/// on the primary color. Screen readers hear "Progresso do dia: 2 de 5
/// hábitos feitos" for the ring.
///
/// When a check-in completes the day ([DailyProgress.justCompleted] between
/// the previous and the new [progress]), the ring pulses once and a
/// [DayCompleteCelebration] plays around it. Not when the card first shows
/// a complete day, and not when the platform asks to disable animations.
class DailyProgressCard extends StatefulWidget {
  const new({required this.progress, super.key});

  final DailyProgress progress;

  /// How many celebrations have started, so tests can tell that one never
  /// played even after the UI settled.
  @visibleForTesting
  static int debugCelebrationCount = 0;

  @override
  State<DailyProgressCard> createState() => _DailyProgressCardState();
}

class _DailyProgressCardState extends State<DailyProgressCard>
    with SingleTickerProviderStateMixin {
  static const double _ringSize = 84;
  static const double _ringStroke = 9;

  /// How far the burst reaches beyond the ring, on each side.
  static const double _burstOverflow = 28;

  late final AnimationController _celebration = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..addStatusListener(_onCelebrationStatus);

  /// 1 → 1.08 → 1 during the first 40% of the celebration.
  late final Animation<double> _pulse =
      TweenSequence([
        TweenSequenceItem(tween: Tween<double>(begin: 1, end: 1.08), weight: 1),
        TweenSequenceItem(tween: Tween<double>(begin: 1.08, end: 1), weight: 1),
      ]).animate(
        CurvedAnimation(
          parent: _celebration,
          curve: const Interval(0, 0.4, curve: Curves.easeInOut),
        ),
      );

  void _onCelebrationStatus(AnimationStatus status) {
    // Rebuild to remove the burst once it is done.
    if (status.isCompleted && mounted) setState(() {});
  }

  @override
  void didUpdateWidget(DailyProgressCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (DailyProgress.justCompleted(oldWidget.progress, widget.progress) &&
        !MediaQuery.disableAnimationsOf(context)) {
      DailyProgressCard.debugCelebrationCount++;
      _celebration.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _celebration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final progress = widget.progress;
    final complete = progress.state == DayProgressState.complete;

    final headline = switch (progress.state) {
      DayProgressState.notStarted => l10n.todayProgressHeadlineNotStarted,
      DayProgressState.inProgress => l10n.todayProgressHeadlineInProgress,
      DayProgressState.complete => l10n.todayProgressHeadlineComplete,
    };
    final subline = complete
        ? l10n.todayProgressCompleteBody
        : l10n.todayProgressRemaining(progress.remaining);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Semantics(
                label: l10n.todayProgressSemantics(
                  progress.done,
                  progress.total,
                ),
                excludeSemantics: true,
                child: ScaleTransition(
                  scale: _pulse,
                  child: ProgressRing(
                    value: progress.value,
                    size: _ringSize,
                    strokeWidth: _ringStroke,
                    color: colors.onPrimary,
                    trackColor: colors.ringTrack,
                    center: Text(
                      l10n.todayProgressValue(progress.done, progress.total),
                      style: textTheme.titleLarge?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              if (_celebration.isAnimating)
                Positioned(
                  left: -_burstOverflow,
                  top: -_burstOverflow,
                  right: -_burstOverflow,
                  bottom: -_burstOverflow,
                  child: DayCompleteCelebration(animation: _celebration),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subline,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
