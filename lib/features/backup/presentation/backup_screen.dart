import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/backup/application/backup_controller.dart';
import 'package:habloom/features/backup/application/backup_providers.dart';
import 'package:habloom/features/backup/domain/backup_parse_result.dart';
import 'package:habloom/features/backup/presentation/backup_formatting.dart';
import 'package:habloom/features/backup/presentation/widgets/backup_info_card.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// "Backup e dados" (spec 007): what Android Auto Backup does, and the
/// manual export and import of every habit and check-in.
class BackupScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  /// Whether the import confirmation is open. The buttons stay disabled
  /// behind it, but show no progress: nothing runs while the user decides.
  bool _confirming = false;

  BackupController get _controller =>
      ref.read(backupControllerProvider.notifier);

  void _show(ScaffoldMessengerState messenger, String message) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    switch (await _controller.export()) {
      case ExportOutcome.saved:
        _show(messenger, l10n.backupExportSuccess);
      case ExportOutcome.failed:
        _show(messenger, l10n.backupExportError);
      case ExportOutcome.cancelled:
        break;
    }
  }

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = _controller;
    switch (await controller.prepareImport()) {
      case ImportCancelled():
        return;
      case ImportUnreadable():
        _show(messenger, l10n.backupImportErrorFailed);
      case ImportRejected(:final error):
        _show(messenger, switch (error) {
          BackupParseError.notABackup => l10n.backupImportErrorNotBackup,
          BackupParseError.newerVersion => l10n.backupImportErrorNewerVersion,
          BackupParseError.corrupt => l10n.backupImportErrorCorrupt,
        });
      case final ImportReady ready:
        final confirmed = mounted && await _confirm(ready);
        if (!confirmed) {
          controller.cancelImport();
          return;
        }
        switch (await controller.confirmImport(ready.document)) {
          case ImportMerged(isUpToDate: true):
            _show(messenger, l10n.backupImportUpToDate);
          case ImportMerged(:final habitsChanged, :final checkInsChanged):
            _show(
              messenger,
              l10n.backupImportSuccess(
                l10n.backupHabitCount(habitsChanged),
                l10n.backupCheckInCount(checkInsChanged),
              ),
            );
          case ImportFailed():
            _show(messenger, l10n.backupImportErrorFailed);
        }
    }
  }

  /// "Importar backup?"; `false` on "Cancelar", back or a tap outside.
  Future<bool> _confirm(ImportReady ready) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _confirming = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupImportConfirmTitle),
        content: Text(
          l10n.backupImportConfirmBody(
            backupDate(l10n, ready.exportedAt),
            l10n.backupHabitCount(ready.habitCount),
            l10n.backupCheckInCount(ready.checkInCount),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.backupImportConfirmAction),
          ),
        ],
      ),
    );
    if (mounted) setState(() => _confirming = false);
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final busy = ref.watch(backupControllerProvider);
    final lastExport = ref.watch(lastExportProvider).value;
    final idle = busy == BackupBusy.idle;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        surfaceTintColor: colors.background,
        title: Text(
          l10n.backupTitle,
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
            BackupInfoCard(
              icon: LucideIcons.cloud,
              title: l10n.backupAutoTitle,
              body: l10n.backupAutoBody,
            ),
            const SizedBox(height: AppSpacing.lg),
            BackupInfoCard(
              icon: LucideIcons.fileText,
              title: l10n.backupManualTitle,
              body: l10n.backupManualBody,
              children: [
                const SizedBox(height: AppSpacing.md),
                Text(
                  lastExport == null
                      ? l10n.backupNeverExported
                      : l10n.backupLastExport(backupDate(l10n, lastExport)),
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: idle ? () => unawaited(_export()) : null,
                  child: busy == BackupBusy.exporting
                      ? _Progress(label: l10n.backupExporting)
                      : Text(l10n.backupExportButton),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: idle ? () => unawaited(_import()) : null,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
                  ),
                  child: busy == BackupBusy.importing && !_confirming
                      ? _Progress(label: l10n.backupImporting)
                      : Text(l10n.backupImportButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A button's content while its operation runs: a spinner and [label].
class _Progress extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SizedBox.square(
        dimension: AppSpacing.lg,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      const SizedBox(width: AppSpacing.sm),
      Flexible(child: Text(label)),
    ],
  );
}
