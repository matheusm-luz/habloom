import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/core/widgets/flower_icon.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The soft green banner under the Agenda: the flower accent, "7 dias
/// floridos em outubro" and "Cada dia completo faz seu jardim crescer.".
/// Read as one sentence by screen readers.
class FloweredDaysBanner extends StatelessWidget {
  const new({required this.count, required this.month, super.key});

  /// Flower dates of [month] up to today.
  final int count;
  final YearMonth month;

  static const double _flowerSize = 40;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;

    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primarySoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              const FlowerIcon(size: _flowerSize),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.agendaFloweredDays(count, monthName(l10n, month)),
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.primaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.todayProgressCompleteBody,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
