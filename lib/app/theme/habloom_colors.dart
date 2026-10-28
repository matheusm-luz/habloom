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
    required this.surface,
    required this.outline,
    required this.outlineStrong,
    required this.surfaceMuted,
    required this.logoPetal,
    required this.logoCenter,
    required this.onPrimary,
    required this.ringTrack,
    required this.flameText,
    required this.alertText,
    required this.checkOutline,
    required this.primaryText,
    required this.barSoft,
    required this.gardenSoil,
    required this.gardenSprout,
    required this.gardenLeaves,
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
    surface: AppColors.surface,
    outline: AppColors.outline,
    outlineStrong: AppColors.outlineStrong,
    surfaceMuted: AppColors.surfaceMuted,
    logoPetal: AppColors.logoPetal,
    logoCenter: AppColors.logoCenter,
    onPrimary: AppColors.onPrimary,
    ringTrack: AppColors.ringTrack,
    flameText: AppColors.flameText,
    alertText: AppColors.alertText,
    checkOutline: AppColors.checkOutline,
    primaryText: AppColors.primaryText,
    barSoft: AppColors.barSoft,
    gardenSoil: AppColors.gardenSoil,
    gardenSprout: AppColors.gardenSprout,
    gardenLeaves: AppColors.gardenLeaves,
  );

  final Color background;
  final Color textPrimary;
  final Color textSecondary;
  final Color primary;
  final Color primarySoft;
  final Color flame;
  final Color flameDeep;
  final Color alertBackground;
  final Color surface;
  final Color outline;
  final Color outlineStrong;
  final Color surfaceMuted;
  final Color logoPetal;
  final Color logoCenter;
  final Color onPrimary;
  final Color ringTrack;
  final Color flameText;
  final Color alertText;
  final Color checkOutline;
  final Color primaryText;
  final Color barSoft;
  final Color gardenSoil;
  final Color gardenSprout;
  final Color gardenLeaves;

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
    Color? surface,
    Color? outline,
    Color? outlineStrong,
    Color? surfaceMuted,
    Color? logoPetal,
    Color? logoCenter,
    Color? onPrimary,
    Color? ringTrack,
    Color? flameText,
    Color? alertText,
    Color? checkOutline,
    Color? primaryText,
    Color? barSoft,
    Color? gardenSoil,
    Color? gardenSprout,
    Color? gardenLeaves,
  }) => HabloomColors(
    background: background ?? this.background,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    primary: primary ?? this.primary,
    primarySoft: primarySoft ?? this.primarySoft,
    flame: flame ?? this.flame,
    flameDeep: flameDeep ?? this.flameDeep,
    alertBackground: alertBackground ?? this.alertBackground,
    surface: surface ?? this.surface,
    outline: outline ?? this.outline,
    outlineStrong: outlineStrong ?? this.outlineStrong,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    logoPetal: logoPetal ?? this.logoPetal,
    logoCenter: logoCenter ?? this.logoCenter,
    onPrimary: onPrimary ?? this.onPrimary,
    ringTrack: ringTrack ?? this.ringTrack,
    flameText: flameText ?? this.flameText,
    alertText: alertText ?? this.alertText,
    checkOutline: checkOutline ?? this.checkOutline,
    primaryText: primaryText ?? this.primaryText,
    barSoft: barSoft ?? this.barSoft,
    gardenSoil: gardenSoil ?? this.gardenSoil,
    gardenSprout: gardenSprout ?? this.gardenSprout,
    gardenLeaves: gardenLeaves ?? this.gardenLeaves,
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
      surface: Color.lerp(surface, other.surface, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineStrong: Color.lerp(outlineStrong, other.outlineStrong, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      logoPetal: Color.lerp(logoPetal, other.logoPetal, t)!,
      logoCenter: Color.lerp(logoCenter, other.logoCenter, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      ringTrack: Color.lerp(ringTrack, other.ringTrack, t)!,
      flameText: Color.lerp(flameText, other.flameText, t)!,
      alertText: Color.lerp(alertText, other.alertText, t)!,
      checkOutline: Color.lerp(checkOutline, other.checkOutline, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      barSoft: Color.lerp(barSoft, other.barSoft, t)!,
      gardenSoil: Color.lerp(gardenSoil, other.gardenSoil, t)!,
      gardenSprout: Color.lerp(gardenSprout, other.gardenSprout, t)!,
      gardenLeaves: Color.lerp(gardenLeaves, other.gardenLeaves, t)!,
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
      other.alertBackground == alertBackground &&
      other.surface == surface &&
      other.outline == outline &&
      other.outlineStrong == outlineStrong &&
      other.surfaceMuted == surfaceMuted &&
      other.logoPetal == logoPetal &&
      other.logoCenter == logoCenter &&
      other.onPrimary == onPrimary &&
      other.ringTrack == ringTrack &&
      other.flameText == flameText &&
      other.alertText == alertText &&
      other.checkOutline == checkOutline &&
      other.primaryText == primaryText &&
      other.barSoft == barSoft &&
      other.gardenSoil == gardenSoil &&
      other.gardenSprout == gardenSprout &&
      other.gardenLeaves == gardenLeaves;

  @override
  int get hashCode => Object.hashAll([
    background,
    textPrimary,
    textSecondary,
    primary,
    primarySoft,
    flame,
    flameDeep,
    alertBackground,
    surface,
    outline,
    outlineStrong,
    surfaceMuted,
    logoPetal,
    logoCenter,
    onPrimary,
    ringTrack,
    flameText,
    alertText,
    checkOutline,
    primaryText,
    barSoft,
    gardenSoil,
    gardenSprout,
    gardenLeaves,
  ]);
}

extension HabloomColorsContext on BuildContext {
  /// The [HabloomColors] of the current theme.
  HabloomColors get habloomColors => Theme.of(this).extension<HabloomColors>()!;
}
