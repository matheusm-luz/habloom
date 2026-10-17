import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/app/theme/app_typography.dart';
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
  );

  final base = ThemeData(colorScheme: colorScheme);
  final textTheme = AppTypography.textTheme(
    base.textTheme,
    AppColors.textPrimary,
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    textTheme: textTheme,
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
    extensions: const [HabloomColors.light],
  );
}
