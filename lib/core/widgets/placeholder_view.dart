import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// Body of a tab whose feature is not built yet: its title and a
/// "coming soon" line.
class PlaceholderView extends StatelessWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppLocalizations.of(context).placeholderComingSoon,
              style: textTheme.bodyLarge?.copyWith(
                color: context.habloomColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
