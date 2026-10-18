import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/app_typography.dart';
import 'package:habloom/app/theme/habit_accent_colors.dart';
import 'package:habloom/app/theme/habloom_colors.dart';

/// The light Habloom theme. Dark mode is not part of the MVP.
ThemeData buildAppTheme() {
  const colorScheme = ColorScheme.light(
    primary: AppColors.primary,
    primaryContainer: AppColors.primarySoft,
    onPrimaryContainer: AppColors.primary,
    secondary: AppColors.flame,
    onSecondary: AppColors.textPrimary,
    secondaryContainer: AppColors.alertBackground,
    onSecondaryContainer: AppColors.flameDeep,
    error: AppColors.flameDeep,
    surface: AppColors.background,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    outline: AppColors.outlineStrong,
    outlineVariant: AppColors.outline,
  );

  final base = ThemeData(colorScheme: colorScheme);
  final textTheme = AppTypography.textTheme(
    base.textTheme,
    AppColors.textPrimary,
  );

  OutlineInputBorder inputBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    textTheme: textTheme,
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.textPrimary,
      foregroundColor: AppColors.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.fab)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        disabledBackgroundColor: AppColors.surfaceMuted,
        disabledForegroundColor: AppColors.textSecondary,
        minimumSize: const Size.fromHeight(56),
        textStyle: textTheme.titleMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
      helperMaxLines: 3,
      errorMaxLines: 2,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      border: inputBorder(AppColors.outlineStrong),
      enabledBorder: inputBorder(AppColors.outlineStrong),
      focusedBorder: inputBorder(AppColors.primary, width: 2),
      errorBorder: inputBorder(AppColors.flameDeep),
      focusedErrorBorder: inputBorder(AppColors.flameDeep, width: 2),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.surface
              : AppColors.surfaceMuted,
        ),
        foregroundColor: const WidgetStatePropertyAll(AppColors.textPrimary),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.surfaceMuted, width: 4),
        ),
        minimumSize: const WidgetStatePropertyAll(
          Size(0, AppSizes.minTouchTarget),
        ),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
          ),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      actionTextColor: AppColors.primarySoft,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.surface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: const BorderSide(color: AppColors.outline),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.background,
      indicatorColor: AppColors.primarySoft,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => textTheme.labelMedium?.copyWith(
          color: states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.textSecondary,
        ),
      ),
    ),
    extensions: const [HabloomColors.light, HabitAccentColors.light],
  );
}
