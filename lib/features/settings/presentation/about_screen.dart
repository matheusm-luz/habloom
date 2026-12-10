import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/widgets/habloom_logo.dart';
import 'package:habloom/features/settings/application/settings_providers.dart';
import 'package:habloom/features/settings/presentation/widgets/settings_row.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// "Sobre o Habloom" (spec 009): the logo, tagline and installed version,
/// the privacy policy (in the browser) and the open-source licenses.
class AboutScreen extends ConsumerWidget {
  const new({super.key});

  /// Key of the version line, so tests can measure it while it loads.
  static const versionKey = Key('about.version');

  Future<void> _openPrivacyPolicy(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final opened = await ref
        .read(privacyPolicyLauncherProvider)
        .open(l10n.localeName);
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.aboutLinkError)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final version = ref.watch(appVersionProvider);
    final versionStyle = textTheme.bodyMedium?.copyWith(
      color: colors.textSecondary,
    );

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        surfaceTintColor: colors.background,
        title: Text(
          l10n.aboutTitle,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            const Center(child: HabloomLogo()),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.aboutTagline,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            // While loading the line keeps its height, so nothing jumps; on
            // an error (never expected on Android) it is left out.
            switch (version) {
              AsyncData(:final value) => Text(
                l10n.aboutVersion(value.name, value.code),
                key: versionKey,
                textAlign: TextAlign.center,
                style: versionStyle,
              ),
              AsyncError() => const SizedBox.shrink(),
              _ => Text(
                '',
                key: versionKey,
                textAlign: TextAlign.center,
                style: versionStyle,
              ),
            },
            const SizedBox(height: AppSpacing.xl),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SettingsRow(
                    icon: LucideIcons.shieldCheck,
                    title: l10n.aboutPrivacyPolicy,
                    kind: SettingsRowKind.external,
                    hint: l10n.aboutPrivacyPolicyHint,
                    onTap: () => unawaited(_openPrivacyPolicy(context, ref)),
                  ),
                  Divider(height: 1, color: colors.outline),
                  SettingsRow(
                    icon: LucideIcons.scrollText,
                    title: l10n.aboutLicenses,
                    onTap: () => unawaited(context.push(AppRoutes.licenses)),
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
