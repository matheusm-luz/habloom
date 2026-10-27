/// Spacing scale from docs/design/design-system.md.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Corner radii from docs/design/design-system.md.
abstract final class AppRadius {
  /// Chips.
  static const double sm = 8;

  /// Notices inside cards ("Sequência em risco").
  static const double notice = 12;

  /// Cards, inputs.
  static const double md = 16;

  /// Primary (filled) buttons.
  static const double button = 18;

  /// Floating action button.
  static const double fab = 20;

  /// Sheets.
  static const double lg = 24;

  /// Pills and rings.
  static const double full = 999;
}

abstract final class AppSizes {
  /// Minimum touch target, in logical pixels.
  static const double minTouchTarget = 48;
}
