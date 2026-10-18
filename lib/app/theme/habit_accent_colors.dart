import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';

/// An accent's icon color and the tint behind it.
typedef HabitAccentPair = ({Color foreground, Color tint});

/// The habit accent palette, exposed through the theme. Each [HabitAccent]
/// maps to a foreground (icon) color and a tint (tile background).
@immutable
class HabitAccentColors extends ThemeExtension<HabitAccentColors> {
  /// `accents` must have an entry for every [HabitAccent].
  const new({required this._accents});

  static const light = HabitAccentColors(
    accents: {
      HabitAccent.green: (
        foreground: AppColors.accentGreen,
        tint: AppColors.accentGreenTint,
      ),
      HabitAccent.blue: (
        foreground: AppColors.accentBlue,
        tint: AppColors.accentBlueTint,
      ),
      HabitAccent.purple: (
        foreground: AppColors.accentPurple,
        tint: AppColors.accentPurpleTint,
      ),
      HabitAccent.indigo: (
        foreground: AppColors.accentIndigo,
        tint: AppColors.accentIndigoTint,
      ),
      HabitAccent.orange: (
        foreground: AppColors.accentOrange,
        tint: AppColors.accentOrangeTint,
      ),
      HabitAccent.teal: (
        foreground: AppColors.accentTeal,
        tint: AppColors.accentTealTint,
      ),
      HabitAccent.rose: (
        foreground: AppColors.accentRose,
        tint: AppColors.accentRoseTint,
      ),
      HabitAccent.ochre: (
        foreground: AppColors.accentOchre,
        tint: AppColors.accentOchreTint,
      ),
    },
  );

  final Map<HabitAccent, HabitAccentPair> _accents;

  /// The icon color of [accent].
  Color foreground(HabitAccent accent) => _accents[accent]!.foreground;

  /// The tile background of [accent].
  Color tint(HabitAccent accent) => _accents[accent]!.tint;

  /// A copy with the pairs in [accents] replaced.
  @override
  HabitAccentColors copyWith({Map<HabitAccent, HabitAccentPair>? accents}) =>
      HabitAccentColors(accents: {..._accents, ...?accents});

  @override
  HabitAccentColors lerp(HabitAccentColors? other, double t) {
    if (other == null) return this;
    return HabitAccentColors(
      accents: {
        for (final accent in HabitAccent.values)
          accent: (
            foreground: Color.lerp(
              foreground(accent),
              other.foreground(accent),
              t,
            )!,
            tint: Color.lerp(tint(accent), other.tint(accent), t)!,
          ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HabitAccentColors &&
      HabitAccent.values.every(
        (accent) => other._accents[accent] == _accents[accent],
      );

  @override
  int get hashCode => Object.hashAll([
    for (final accent in HabitAccent.values) _accents[accent],
  ]);
}

extension HabitAccentColorsContext on BuildContext {
  /// The [HabitAccentColors] of the current theme.
  HabitAccentColors get habitAccentColors =>
      Theme.of(this).extension<HabitAccentColors>()!;
}
