import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
// The Agenda's garden values; another feature's `domain/` is allowed
// (AGENTS.md rule 4).
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The four garden levels, each a small tile in its look and its name:
/// "Terra", "Broto", "Folhas", "Flor".
class GardenLegend extends StatelessWidget {
  const new({super.key});

  static const double _swatchSize = 24;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.habloomColors.textSecondary);
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [
        for (final level in GardenLevel.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: _swatchSize,
                child: GardenTile(level: level),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(l10n.agendaLevelLegend(level.name), style: style),
            ],
          ),
      ],
    );
  }
}
