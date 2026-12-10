import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The Agenda header: "Seu jardim de hábitos" above the month title
/// ("Outubro de 2026"), and the previous / next month buttons, disabled at
/// the ends of the range. The title stays on one line, scaling down when it
/// does not fit.
class GardenHeader extends StatelessWidget {
  const new({
    required this.month,
    required this.canShowPrevious,
    required this.canShowNext,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final YearMonth month;
  final bool canShowPrevious;
  final bool canShowNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final title = toBeginningOfSentenceCase(
      DateFormat.yMMMM(l10n.localeName)
          .format(DateTime(month.year, month.month)),
      l10n.localeName,
    );

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.agendaSubtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Semantics(
                header: true,
                // One line always: on narrow screens and large text sizes a
                // long month ("Dezembro de 2026") scales down instead of
                // wrapping.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.agendaPreviousMonth,
          onPressed: canShowPrevious ? onPrevious : null,
          icon: const Icon(LucideIcons.chevronLeft),
        ),
        IconButton(
          tooltip: l10n.agendaNextMonth,
          onPressed: canShowNext ? onNext : null,
          icon: const Icon(LucideIcons.chevronRight),
        ),
      ],
    );
  }
}
