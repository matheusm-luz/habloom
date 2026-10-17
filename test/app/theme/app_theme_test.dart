import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/app/theme/app_typography.dart';
import 'package:habloom/app/theme/habloom_colors.dart';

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
    test('is registered on the theme with all 8 tokens', () {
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
    });

    test('copyWith replaces only the given tokens', () {
      const red = Color(0xFFFF0000);
      final copy = HabloomColors.light.copyWith(flame: red);
      expect(copy.flame, red);
      expect(copy.primary, HabloomColors.light.primary);
      expect(copy.background, HabloomColors.light.background);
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
}
