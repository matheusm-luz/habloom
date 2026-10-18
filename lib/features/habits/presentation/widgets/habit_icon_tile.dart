import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habit_accent_colors.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';

/// A habit's icon on its accent tint, 44x44. [muted] (archived habits) uses
/// the secondary text color on the muted surface instead. Decorative: the
/// habit name next to it carries the meaning.
class HabitIconTile extends StatelessWidget {
  const new({required this.icon, this.muted = false, super.key});

  final HabitIcon icon;
  final bool muted;

  static const double size = 44;
  static const double _iconSize = 22;

  @override
  Widget build(BuildContext context) {
    final accents = context.habitAccentColors;
    final colors = context.habloomColors;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: muted ? colors.surfaceMuted : accents.tint(icon.accent),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(
            icon.iconData,
            size: _iconSize,
            color: muted
                ? colors.textSecondary
                : accents.foreground(icon.accent),
          ),
        ),
      ),
    );
  }
}
