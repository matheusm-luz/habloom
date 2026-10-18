import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/domain/habit_draft.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// "Todos os dias" / "Dias específicos", the 7 weekday toggles (Monday
/// first) and the "no day selected" error.
class FrequencyPicker extends StatelessWidget {
  const new({
    required this.mode,
    required this.weekdays,
    required this.showError,
    required this.onDaily,
    required this.onSpecific,
    required this.onToggleWeekday,
    super.key,
  });

  final ScheduleMode mode;

  /// The selected ISO weekdays (all 7 in daily mode).
  final Set<int> weekdays;
  final bool showError;
  final VoidCallback onDaily;
  final VoidCallback onSpecific;
  final ValueChanged<int> onToggleWeekday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<ScheduleMode>(
          segments: [
            ButtonSegment(
              value: ScheduleMode.daily,
              label: Text(l10n.scheduleEveryDay),
            ),
            ButtonSegment(
              value: ScheduleMode.specific,
              label: Text(l10n.scheduleSpecificDays),
            ),
          ],
          selected: {mode},
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          onSelectionChanged: (selection) =>
              selection.single == ScheduleMode.daily ? onDaily() : onSpecific(),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            for (var day = 1; day <= 7; day++)
              Expanded(
                child: _WeekdayToggle(
                  letter: weekdayLetter(l10n, day),
                  name: weekdayLongName(l10n, day),
                  selected:
                      mode == ScheduleMode.daily || weekdays.contains(day),
                  onTap: () => onToggleWeekday(day),
                ),
              ),
          ],
        ),
        if (showError) ...[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.habitFormWeekdaysError,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.flameDeep),
            ),
          ),
        ],
      ],
    );
  }
}

/// A round weekday button. The tap target is the whole cell (48 dp high);
/// the circle shrinks on narrow screens.
class _WeekdayToggle extends StatelessWidget {
  const new({
    required this.letter,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  static const double _maxCircle = 44;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        label: name,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            height: AppSizes.minTouchTarget,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = math.min(constraints.maxWidth - 2, _maxCircle);
                return Center(
                  child: Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? colors.textPrimary : colors.surface,
                      border: Border.all(
                        color: selected
                            ? colors.textPrimary
                            : colors.outlineStrong,
                      ),
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        letter,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? colors.surface
                              : colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
