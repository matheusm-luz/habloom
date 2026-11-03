import 'dart:async';

import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The "Lembrete" row of the habit form: a switch, the time field while on,
/// and a hint when notifications are not allowed (spec 006).
class ReminderField extends StatelessWidget {
  const new({
    required this.on,
    required this.time,
    required this.access,
    required this.onChanged,
    required this.onTimeChanged,
    required this.onRequest,
    required this.onOpenSettings,
    super.key,
  });

  final bool on;
  final LocalTime time;

  /// The notification permission, or `null` while it is read. The hint shows
  /// only when [on] and it is denied or blocked.
  final NotificationAccess? access;

  final ValueChanged<bool> onChanged;
  final ValueChanged<LocalTime> onTimeChanged;

  /// "Permitir": asks for the permission again.
  final VoidCallback onRequest;

  /// "Abrir configurações": opens the app's notification settings.
  final VoidCallback onOpenSettings;

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: time.hour, minute: time.minute),
    );
    if (picked != null) onTimeChanged(LocalTime(picked.hour, picked.minute));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final formatted = formatReminderTime(context, time);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.habitFormReminderLabel,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    on
                        ? l10n.habitFormReminderHelper
                        : l10n.habitFormReminderOff,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // Own nodes, so the switch and the time field are announced
            // apart from the row's texts (AC21).
            Semantics(
              container: true,
              label: l10n.habitFormReminderSwitch,
              child: Switch(value: on, onChanged: onChanged),
            ),
          ],
        ),
        if (on) ...[
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              container: true,
              button: true,
              label: l10n.habitFormReminderTime(formatted),
              onTap: () => unawaited(_pickTime(context)),
              excludeSemantics: true,
              child: OutlinedButton.icon(
                onPressed: () => unawaited(_pickTime(context)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.minTouchTarget),
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.outline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: const Icon(LucideIcons.clock),
                label: Text(formatted),
              ),
            ),
          ),
          if (access
              case NotificationAccess.denied || NotificationAccess.blocked) ...[
            const SizedBox(height: AppSpacing.sm),
            _PermissionHint(
              blocked: access == NotificationAccess.blocked,
              onRequest: onRequest,
              onOpenSettings: onOpenSettings,
            ),
          ],
        ],
      ],
    );
  }
}

/// "As notificações estão desativadas…" with "Permitir" or
/// "Abrir configurações".
class _PermissionHint extends StatelessWidget {
  const new({
    required this.blocked,
    required this.onRequest,
    required this.onOpenSettings,
  });

  final bool blocked;
  final VoidCallback onRequest;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.alertBackground,
        borderRadius: BorderRadius.circular(AppRadius.notice),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.bellOff, color: colors.alertText, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.habitFormReminderPermissionHint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.alertText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: blocked ? onOpenSettings : onRequest,
                style: TextButton.styleFrom(
                  foregroundColor: colors.alertText,
                  minimumSize: const Size(
                    AppSizes.minTouchTarget,
                    AppSizes.minTouchTarget,
                  ),
                ),
                child: Text(
                  blocked
                      ? l10n.habitFormReminderPermissionSettings
                      : l10n.habitFormReminderPermissionAllow,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
