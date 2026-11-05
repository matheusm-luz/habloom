import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/widgets/flame_icon.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

const double _tile = 56;
const double _icon = 64;

/// Welcome: the garden levels in a row, soil to flower. Decorative.
class OnboardingGardenIllustration extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final level in GardenLevel.values) ...[
          if (level != GardenLevel.soil) const SizedBox(width: AppSpacing.sm),
          SizedBox.square(
            dimension: _tile,
            child: GardenTile(level: level),
          ),
        ],
      ],
    ),
  );
}

/// Streak and shield: the flame and the shield. Decorative.
class OnboardingStreakIllustration extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const FlameIcon(size: _icon),
        const SizedBox(width: AppSpacing.xl),
        Icon(
          LucideIcons.shield,
          size: _icon,
          color: context.habloomColors.primary,
        ),
      ],
    ),
  );
}

/// Notifications: a bell. Decorative.
class OnboardingBellIllustration extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Icon(
      LucideIcons.bell,
      size: _icon,
      color: context.habloomColors.primary,
    ),
  );
}
