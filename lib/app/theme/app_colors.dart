import 'dart:ui';

/// Raw color tokens from docs/design/design-system.md.
///
/// This is the only file allowed to contain hex color literals. Widgets read
/// colors from `Theme.of(context)`, `context.habloomColors` or
/// `context.habitAccentColors`.
abstract final class AppColors {
  /// App background.
  static const background = Color(0xFFFBF7F0);

  /// Main text.
  static const textPrimary = Color(0xFF22302A);

  /// Secondary text, captions.
  static const textSecondary = Color(0xFF5E6B63);

  /// Main green: buttons, logo text, completed states.
  static const primary = Color(0xFF2E7D50);

  /// Light green surfaces, chips, garden low levels.
  static const primarySoft = Color(0xFFE3F0E6);

  /// Streak flame.
  static const flame = Color(0xFFF08A3C);

  /// Flame accent, at-risk text.
  static const flameDeep = Color(0xFFC85A12);

  /// "Streak at risk" banner.
  static const alertBackground = Color(0xFFFFF1E4);

  /// Cards and inputs.
  static const surface = Color(0xFFFFFFFF);

  /// Card borders.
  static const outline = Color(0xFFECE5D8);

  /// Input and chip borders.
  static const outlineStrong = Color(0xFFDCD3C3);

  /// Segmented control track, muted (archived) icon tiles.
  static const surfaceMuted = Color(0xFFEFE9DE);

  /// Logo flower petals.
  static const logoPetal = Color(0xFFF6B26B);

  /// Logo flower center.
  static const logoCenter = Color(0xFFFFE08A);

  /// Text and marks on [primary]: progress ring arc and number, progress
  /// card text, the check mark (5.04:1 on [primary]).
  static const onPrimary = Color(0xFFFFFFFF);

  /// Progress ring track on [primary] (white arc on it: 3.33:1).
  static const ringTrack = Color(0xFF5A9A74);

  /// Streak label text (6.60:1 on [surface]; [flameDeep] is too light for
  /// small text).
  static const flameText = Color(0xFF9A430B);

  /// "Streak at risk" text (6.89:1 on [alertBackground]).
  static const alertText = Color(0xFF8A3D0A);

  /// Unchecked check circle border (3.40:1 on [surface]).
  static const checkOutline = Color(0xFF948A79);

  /// Text in the highlighted shield level tile (6.75:1 on [primarySoft];
  /// [primary] is only 4.29:1).
  static const primaryText = Color(0xFF1F5C39);

  /// Weekly chart bars of incomplete weeks (decorative: each value is printed
  /// and announced).
  static const barSoft = Color(0xFF9CC7AC);

  /// Agenda `soil` garden tile; its number is [textSecondary] (4.74:1).
  static const gardenSoil = Color(0xFFF1ECE2);

  /// Agenda `sprout` garden tile; number and icon [primaryText] (6.42:1).
  static const gardenSprout = Color(0xFFDCEBDF);

  /// Agenda `leaves` garden tile; number and icon [primaryText] (4.67:1).
  static const gardenLeaves = Color(0xFFA9D0B5);

  // Habit accents (icon foreground on its tint). Icon-on-tint contrast is at
  // least 4.2:1 for every pair.

  static const Color accentGreen = primary;
  static const Color accentGreenTint = primarySoft;
  static const accentBlue = Color(0xFF2563A8);
  static const accentBlueTint = Color(0xFFE4EEF8);
  static const accentPurple = Color(0xFF7A4BB0);
  static const accentPurpleTint = Color(0xFFEFE7F8);
  static const accentIndigo = Color(0xFF3B4A8C);
  static const accentIndigoTint = Color(0xFFE6E9F6);
  static const accentOrange = Color(0xFFB9520F);
  static const accentOrangeTint = Color(0xFFFBEBDD);
  static const accentTeal = Color(0xFF1F7A75);
  static const accentTealTint = Color(0xFFE0F1EF);
  static const accentRose = Color(0xFFB03A5B);
  static const accentRoseTint = Color(0xFFF9E6EC);
  static const accentOchre = Color(0xFF8A6410);
  static const accentOchreTint = Color(0xFFF6EED9);
}
