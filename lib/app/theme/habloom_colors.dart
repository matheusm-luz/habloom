import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_colors.dart';

/// The Habloom color tokens, exposed through the theme so widgets never use
/// raw colors.
@immutable
class HabloomColors extends ThemeExtension<HabloomColors> {
  const new({
    required this.background,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.primarySoft,
    required this.flame,
    required this.flameDeep,
    required this.alertBackground,
  });

  static const light = HabloomColors(
    background: AppColors.background,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    primary: AppColors.primary,
    primarySoft: AppColors.primarySoft,
    flame: AppColors.flame,
    flameDeep: AppColors.flameDeep,
    alertBackground: AppColors.alertBackground,
  );

  final Color background;
  final Color textPrimary;
  final Color textSecondary;
  final Color primary;
  final Color primarySoft;
  final Color flame;
  final Color flameDeep;
  final Color alertBackground;

  @override
  HabloomColors copyWith({
    Color? background,
    Color? textPrimary,
    Color? textSecondary,
    Color? primary,
    Color? primarySoft,
    Color? flame,
    Color? flameDeep,
    Color? alertBackground,
  }) => HabloomColors(
    background: background ?? this.background,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    primary: primary ?? this.primary,
    primarySoft: primarySoft ?? this.primarySoft,
    flame: flame ?? this.flame,
    flameDeep: flameDeep ?? this.flameDeep,
    alertBackground: alertBackground ?? this.alertBackground,
  );

  @override
  HabloomColors lerp(HabloomColors? other, double t) {
    if (other == null) return this;
    return HabloomColors(
      background: Color.lerp(background, other.background, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      flame: Color.lerp(flame, other.flame, t)!,
      flameDeep: Color.lerp(flameDeep, other.flameDeep, t)!,
      alertBackground: Color.lerp(alertBackground, other.alertBackground, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HabloomColors &&
      other.background == background &&
      other.textPrimary == textPrimary &&
      other.textSecondary == textSecondary &&
      other.primary == primary &&
      other.primarySoft == primarySoft &&
      other.flame == flame &&
      other.flameDeep == flameDeep &&
      other.alertBackground == alertBackground;

  @override
  int get hashCode => Object.hash(
    background,
    textPrimary,
    textSecondary,
    primary,
    primarySoft,
    flame,
    flameDeep,
    alertBackground,
  );
}

extension HabloomColorsContext on BuildContext {
  /// The [HabloomColors] of the current theme.
  HabloomColors get habloomColors => Theme.of(this).extension<HabloomColors>()!;
}
