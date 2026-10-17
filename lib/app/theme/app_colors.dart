import 'dart:ui';

/// Raw color tokens from docs/design/design-system.md.
///
/// This is the only file allowed to contain hex color literals. Widgets read
/// colors from `Theme.of(context)` or `context.habloomColors`.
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
}
