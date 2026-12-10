import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/settings/presentation/widgets/settings_row.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// "Configurações" (spec 009): the entry to Backup e dados and to About.
class SettingsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        surfaceTintColor: colors.background,
        title: Text(
          l10n.settingsTitle,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SettingsRow(
                    icon: LucideIcons.archive,
                    title: l10n.settingsBackupRow,
                    subtitle: l10n.settingsBackupSubtitle,
                    onTap: () =>
                        unawaited(context.push(AppRoutes.settingsBackup)),
                  ),
                  Divider(height: 1, color: colors.outline),
                  SettingsRow(
                    icon: LucideIcons.info,
                    title: l10n.settingsAboutRow,
                    onTap: () => unawaited(context.push(AppRoutes.about)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
