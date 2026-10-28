import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/app/theme/app_typography.dart';
import 'package:habloom/app/theme/habit_accent_colors.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';

void main() {
  final theme = buildAppTheme();

  test('background is the warm off-white token', () {
    expect(AppColors.background, const Color(0xFFFBF7F0));
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.colorScheme.surface, AppColors.background);
  });

  test('primary is the main green token', () {
    expect(theme.colorScheme.primary, AppColors.primary);
  });

  test('display, headline and title styles use Bricolage Grotesque', () {
    final text = theme.textTheme;
    for (final style in [
      text.displayLarge,
      text.displayMedium,
      text.displaySmall,
      text.headlineLarge,
      text.headlineMedium,
      text.headlineSmall,
      text.titleLarge,
      text.titleMedium,
      text.titleSmall,
    ]) {
      expect(style?.fontFamily, AppTypography.displayFamily);
    }
    expect(AppTypography.displayFamily, 'BricolageGrotesque');
  });

  test('body and label styles use DM Sans', () {
    final text = theme.textTheme;
    for (final style in [
      text.bodyLarge,
      text.bodyMedium,
      text.bodySmall,
      text.labelLarge,
      text.labelMedium,
      text.labelSmall,
    ]) {
      expect(style?.fontFamily, AppTypography.bodyFamily);
    }
    expect(AppTypography.bodyFamily, 'DMSans');
  });

  test('text uses the primary text color', () {
    expect(theme.textTheme.bodyMedium?.color, AppColors.textPrimary);
    expect(theme.textTheme.titleLarge?.color, AppColors.textPrimary);
  });

  group('HabloomColors', () {
    test('new surface and logo tokens have the plan values', () {
      expect(AppColors.surface, const Color(0xFFFFFFFF));
      expect(AppColors.outline, const Color(0xFFECE5D8));
      expect(AppColors.outlineStrong, const Color(0xFFDCD3C3));
      expect(AppColors.surfaceMuted, const Color(0xFFEFE9DE));
      expect(AppColors.logoPetal, const Color(0xFFF6B26B));
      expect(AppColors.logoCenter, const Color(0xFFFFE08A));
    });

    test('is registered on the theme with all 24 tokens', () {
      final colors = theme.extension<HabloomColors>();
      expect(colors, isNotNull);
      expect(colors!.background, AppColors.background);
      expect(colors.textPrimary, AppColors.textPrimary);
      expect(colors.textSecondary, AppColors.textSecondary);
      expect(colors.primary, AppColors.primary);
      expect(colors.primarySoft, AppColors.primarySoft);
      expect(colors.flame, AppColors.flame);
      expect(colors.flameDeep, AppColors.flameDeep);
      expect(colors.alertBackground, AppColors.alertBackground);
      expect(colors.surface, AppColors.surface);
      expect(colors.outline, AppColors.outline);
      expect(colors.outlineStrong, AppColors.outlineStrong);
      expect(colors.surfaceMuted, AppColors.surfaceMuted);
      expect(colors.logoPetal, AppColors.logoPetal);
      expect(colors.logoCenter, AppColors.logoCenter);
      expect(colors.onPrimary, AppColors.onPrimary);
      expect(colors.ringTrack, AppColors.ringTrack);
      expect(colors.flameText, AppColors.flameText);
      expect(colors.alertText, AppColors.alertText);
      expect(colors.checkOutline, AppColors.checkOutline);
      expect(colors.primaryText, AppColors.primaryText);
      expect(colors.barSoft, AppColors.barSoft);
      expect(colors.gardenSoil, AppColors.gardenSoil);
      expect(colors.gardenSprout, AppColors.gardenSprout);
      expect(colors.gardenLeaves, AppColors.gardenLeaves);
    });

    test('spec 004 garden tokens have the plan values', () {
      expect(AppColors.gardenSoil, const Color(0xFFF1ECE2));
      expect(AppColors.gardenSprout, const Color(0xFFDCEBDF));
      expect(AppColors.gardenLeaves, const Color(0xFFA9D0B5));
    });

    test('spec 004 garden tokens meet their contrast minimums', () {
      final pairs = <(String, Color, Color)>[
        (
          'textSecondary on gardenSoil',
          AppColors.textSecondary,
          AppColors.gardenSoil,
        ),
        (
          'primaryText on gardenSprout',
          AppColors.primaryText,
          AppColors.gardenSprout,
        ),
        (
          'primaryText on gardenLeaves',
          AppColors.primaryText,
          AppColors.gardenLeaves,
        ),
        ('onPrimary on primary', AppColors.onPrimary, AppColors.primary),
      ];
      for (final (name, foreground, background) in pairs) {
        expect(
          contrastRatio(foreground, background),
          greaterThanOrEqualTo(4.5),
          reason: name,
        );
      }
    });

    test('spec 003 tokens have the plan values', () {
      expect(AppColors.primaryText, const Color(0xFF1F5C39));
      expect(AppColors.barSoft, const Color(0xFF9CC7AC));
    });

    test('spec 003 tokens meet their contrast minimums', () {
      expect(
        contrastRatio(AppColors.primaryText, AppColors.primarySoft),
        greaterThanOrEqualTo(4.5),
        reason: 'primaryText on primarySoft',
      );
      expect(
        contrastRatio(AppColors.primary, AppColors.surfaceMuted),
        greaterThanOrEqualTo(3),
        reason: 'done cell vs missed cell',
      );
    });

    test('spec 002 tokens have the plan values', () {
      expect(AppColors.onPrimary, const Color(0xFFFFFFFF));
      expect(AppColors.ringTrack, const Color(0xFF5A9A74));
      expect(AppColors.flameText, const Color(0xFF9A430B));
      expect(AppColors.alertText, const Color(0xFF8A3D0A));
      expect(AppColors.checkOutline, const Color(0xFF948A79));
    });

    test('spec 002 tokens meet their contrast minimums', () {
      final pairs = <(String, Color, Color, double)>[
        ('onPrimary on primary', AppColors.onPrimary, AppColors.primary, 4.5),
        ('flameText on surface', AppColors.flameText, AppColors.surface, 4.5),
        (
          'alertText on alertBackground',
          AppColors.alertText,
          AppColors.alertBackground,
          4.5,
        ),
        (
          'checkOutline on surface',
          AppColors.checkOutline,
          AppColors.surface,
          3,
        ),
        ('onPrimary on ringTrack', AppColors.onPrimary, AppColors.ringTrack, 3),
      ];
      for (final (name, foreground, background, minimum) in pairs) {
        expect(
          contrastRatio(foreground, background),
          greaterThanOrEqualTo(minimum),
          reason: name,
        );
      }
    });

    test('copyWith replaces only the given tokens', () {
      const red = Color(0xFFFF0000);
      final copy = HabloomColors.light.copyWith(
        flame: red,
        outline: red,
        ringTrack: red,
        barSoft: red,
        gardenSoil: red,
        gardenLeaves: red,
      );
      expect(copy.flame, red);
      expect(copy.gardenSoil, red);
      expect(copy.gardenLeaves, red);
      expect(copy.gardenSprout, HabloomColors.light.gardenSprout);
      expect(copy.barSoft, red);
      expect(copy.primaryText, HabloomColors.light.primaryText);
      expect(copy.outline, red);
      expect(copy.ringTrack, red);
      expect(copy.onPrimary, HabloomColors.light.onPrimary);
      expect(copy.primary, HabloomColors.light.primary);
      expect(copy.surface, HabloomColors.light.surface);
    });

    test('lerp interpolates every token', () {
      const black = Color(0xFF000000);
      const white = Color(0xFFFFFFFF);
      const a = HabloomColors(
        background: black,
        textPrimary: black,
        textSecondary: black,
        primary: black,
        primarySoft: black,
        flame: black,
        flameDeep: black,
        alertBackground: black,
        surface: black,
        outline: black,
        outlineStrong: black,
        surfaceMuted: black,
        logoPetal: black,
        logoCenter: black,
        onPrimary: black,
        ringTrack: black,
        flameText: black,
        alertText: black,
        checkOutline: black,
        primaryText: black,
        barSoft: black,
        gardenSoil: black,
        gardenSprout: black,
        gardenLeaves: black,
      );
      final b = a.copyWith(
        background: white,
        textPrimary: white,
        textSecondary: white,
        primary: white,
        primarySoft: white,
        flame: white,
        flameDeep: white,
        alertBackground: white,
        surface: white,
        outline: white,
        outlineStrong: white,
        surfaceMuted: white,
        logoPetal: white,
        logoCenter: white,
        onPrimary: white,
        ringTrack: white,
        flameText: white,
        alertText: white,
        checkOutline: white,
        primaryText: white,
        barSoft: white,
        gardenSoil: white,
        gardenSprout: white,
        gardenLeaves: white,
      );
      expect(a.lerp(b, 0), a);
      expect(a.lerp(b, 1), b);
      final mid = Color.lerp(black, white, 0.5);
      final half = a.lerp(b, 0.5);
      for (final color in [
        half.background,
        half.textPrimary,
        half.textSecondary,
        half.primary,
        half.primarySoft,
        half.flame,
        half.flameDeep,
        half.alertBackground,
        half.surface,
        half.outline,
        half.outlineStrong,
        half.surfaceMuted,
        half.logoPetal,
        half.logoCenter,
        half.onPrimary,
        half.ringTrack,
        half.flameText,
        half.alertText,
        half.checkOutline,
        half.primaryText,
        half.barSoft,
        half.gardenSoil,
        half.gardenSprout,
        half.gardenLeaves,
      ]) {
        expect(color, mid);
      }
    });

    testWidgets('is reachable from a BuildContext', (tester) async {
      late HabloomColors colors;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              colors = context.habloomColors;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(colors, HabloomColors.light);
    });
  });

  group('HabitAccentColors', () {
    // The plan's accent table: foreground / tint.
    const table = <HabitAccent, (int, int)>{
      HabitAccent.green: (0xFF2E7D50, 0xFFE3F0E6),
      HabitAccent.blue: (0xFF2563A8, 0xFFE4EEF8),
      HabitAccent.purple: (0xFF7A4BB0, 0xFFEFE7F8),
      HabitAccent.indigo: (0xFF3B4A8C, 0xFFE6E9F6),
      HabitAccent.orange: (0xFFB9520F, 0xFFFBEBDD),
      HabitAccent.teal: (0xFF1F7A75, 0xFFE0F1EF),
      HabitAccent.rose: (0xFFB03A5B, 0xFFF9E6EC),
      HabitAccent.ochre: (0xFF8A6410, 0xFFF6EED9),
    };

    test('is registered on the theme', () {
      expect(theme.extension<HabitAccentColors>(), HabitAccentColors.light);
    });

    test('every accent resolves to the plan foreground and tint', () {
      const colors = HabitAccentColors.light;
      for (final accent in HabitAccent.values) {
        final (foreground, tint) = table[accent]!;
        expect(colors.foreground(accent), Color(foreground), reason: '$accent');
        expect(colors.tint(accent), Color(tint), reason: '$accent');
      }
    });

    test('copyWith replaces only the given accents', () {
      const red = Color(0xFFFF0000);
      final copy = HabitAccentColors.light.copyWith(
        accents: {HabitAccent.rose: (foreground: red, tint: red)},
      );
      expect(copy.foreground(HabitAccent.rose), red);
      expect(copy.tint(HabitAccent.rose), red);
      expect(
        copy.foreground(HabitAccent.green),
        HabitAccentColors.light.foreground(HabitAccent.green),
      );
    });

    test('lerp interpolates every accent', () {
      const black = Color(0xFF000000);
      const white = Color(0xFFFFFFFF);
      final a = HabitAccentColors(
        accents: {
          for (final accent in HabitAccent.values)
            accent: (foreground: black, tint: white),
        },
      );
      final b = HabitAccentColors(
        accents: {
          for (final accent in HabitAccent.values)
            accent: (foreground: white, tint: black),
        },
      );
      expect(a.lerp(b, 0), a);
      expect(a.lerp(b, 1), b);
      final mid = Color.lerp(black, white, 0.5);
      final half = a.lerp(b, 0.5);
      for (final accent in HabitAccent.values) {
        expect(half.foreground(accent), mid);
        expect(half.tint(accent), mid);
      }
    });

    testWidgets('is reachable from a BuildContext', (tester) async {
      late HabitAccentColors colors;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              colors = context.habitAccentColors;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(colors, HabitAccentColors.light);
    });
  });

  group('component themes', () {
    test('FAB is dark with a 20 radius', () {
      final fab = theme.floatingActionButtonTheme;
      expect(fab.backgroundColor, AppColors.textPrimary);
      expect(fab.foregroundColor, AppColors.surface);
      expect(
        (fab.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(AppRadius.fab),
      );
    });

    test('filled button is 56 high with an 18 radius', () {
      final style = theme.filledButtonTheme.style!;
      expect(style.minimumSize?.resolve({})?.height, 56);
      final shape = style.shape!.resolve({})! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(AppRadius.button));
      expect(style.backgroundColor?.resolve({}), AppColors.primary);
    });

    test('input is filled with the surface color and outlined', () {
      final input = theme.inputDecorationTheme;
      expect(input.filled, isTrue);
      expect(input.fillColor, AppColors.surface);
      expect(
        (input.enabledBorder! as OutlineInputBorder).borderSide.color,
        AppColors.outlineStrong,
      );
      expect(
        (input.focusedBorder! as OutlineInputBorder).borderSide.color,
        AppColors.primary,
      );
    });

    test('segmented button uses the muted track', () {
      final style = theme.segmentedButtonTheme.style!;
      expect(style.backgroundColor?.resolve({}), AppColors.surfaceMuted);
      expect(
        style.backgroundColor?.resolve({WidgetState.selected}),
        AppColors.surface,
      );
    });

    test('snackbar is floating and dark', () {
      final snackBar = theme.snackBarTheme;
      expect(snackBar.behavior, SnackBarBehavior.floating);
      expect(snackBar.backgroundColor, AppColors.textPrimary);
      expect(snackBar.actionTextColor, AppColors.primarySoft);
    });

    test('card is flat on the surface color with an outline', () {
      final card = theme.cardTheme;
      expect(card.color, AppColors.surface);
      expect(card.elevation, 0);
      final shape = card.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(AppRadius.md));
      expect(shape.side.color, AppColors.outline);
    });
  });
}

/// The WCAG 2 contrast ratio of two opaque colors.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (light, dark) = la > lb ? (la, lb) : (lb, la);
  return (light + 0.05) / (dark + 0.05);
}
