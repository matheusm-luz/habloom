import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habit_accent_colors.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';

/// A habit's icon on its accent tint, [size] square (44 by default, the
/// icon at half of it). [muted] (archived habits) uses
/// the secondary text color on the muted surface instead. Decorative: the
/// habit name next to it carries the meaning.
class HabitIconTile extends StatelessWidget {
  const new({
    required this.icon,
    this.muted = false,
    this.size = defaultSize,
    super.key,
  });

  final HabitIcon icon;
  final bool muted;
  final double size;

  static const double defaultSize = 44;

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
            size: size / 2,
            color: muted
                ? colors.textSecondary
                : accents.foreground(icon.accent),
          ),
        ),
      ),
    );
  }
}
