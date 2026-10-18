import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The two empty states of Today.
enum TodayEmptyKind {
  /// No active habit at all: invites the user to create one.
  noHabits,

  /// Active habits exist, but none is scheduled today.
  freeDay,
}

class TodayEmptyState extends StatelessWidget {
  const new({required this.kind, this.onCreate, super.key});

  final TodayEmptyKind kind;

  /// The "Criar hábito" action; used by [TodayEmptyKind.noHabits].
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final (icon, title, body) = switch (kind) {
      TodayEmptyKind.noHabits => (
        LucideIcons.sprout,
        l10n.todayEmptyTitle,
        l10n.todayEmptyBody,
      ),
      TodayEmptyKind.freeDay => (
        LucideIcons.sun,
        l10n.todayFreeDayTitle,
        l10n.todayFreeDayBody,
      ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Icon(icon, color: colors.primary),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              body,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (kind == TodayEmptyKind.noHabits) ...[
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: onCreate,
                child: Text(l10n.habitFormCreate),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
