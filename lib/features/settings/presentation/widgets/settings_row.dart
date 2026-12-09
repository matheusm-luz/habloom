import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// What a [SettingsRow] does when tapped, shown by its trailing icon.
enum SettingsRowKind {
  /// Opens another screen of the app (chevron).
  screen,

  /// Opens a link outside the app (external-link icon).
  external,
}

/// A tappable row of the Settings and About screens: a leading stroke
/// [icon], a [title], an optional [subtitle] and a trailing icon for [kind].
/// At least 48 dp tall; announced as one button, with an optional [hint].
class SettingsRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.kind = SettingsRowKind.screen,
    this.hint,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final SettingsRowKind kind;
  final String? hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final subtitle = this.subtitle;

    return MergeSemantics(
      child: Semantics(
        button: true,
        hint: hint,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(icon, color: colors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            subtitle,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(switch (kind) {
                    SettingsRowKind.screen => LucideIcons.chevronRight,
                    SettingsRowKind.external => LucideIcons.externalLink,
                  }, color: colors.textSecondary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
