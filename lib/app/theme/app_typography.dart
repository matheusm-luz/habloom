import 'package:flutter/material.dart';

/// Font families bundled in `assets/fonts/` (see pubspec.yaml).
abstract final class AppTypography {
  /// Bricolage Grotesque: screen titles, logo text, big numbers.
  static const displayFamily = 'BricolageGrotesque';

  /// DM Sans: body text and the rest of the UI.
  static const bodyFamily = 'DMSans';

  /// Applies the Habloom families and [color] to the Material 3 [base] text
  /// theme: display, headline and title roles use [displayFamily]; body and
  /// label roles use [bodyFamily].
  static TextTheme textTheme(TextTheme base, Color color) {
    TextStyle? display(TextStyle? style) =>
        style?.copyWith(fontFamily: displayFamily, color: color);
    TextStyle? body(TextStyle? style) =>
        style?.copyWith(fontFamily: bodyFamily, color: color);

    return base.copyWith(
      displayLarge: display(base.displayLarge),
      displayMedium: display(base.displayMedium),
      displaySmall: display(base.displaySmall),
      headlineLarge: display(base.headlineLarge),
      headlineMedium: display(base.headlineMedium),
      headlineSmall: display(base.headlineSmall),
      titleLarge: display(base.titleLarge),
      titleMedium: display(base.titleMedium),
      titleSmall: display(base.titleSmall),
      bodyLarge: body(base.bodyLarge),
      bodyMedium: body(base.bodyMedium),
      bodySmall: body(base.bodySmall),
      labelLarge: body(base.labelLarge),
      labelMedium: body(base.labelMedium),
      labelSmall: body(base.labelSmall),
    );
  }
}
