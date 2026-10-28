import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/streaks/domain/shield.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The shield card of Habit detail: "Escudo nível N ativo" (or "Escudo
/// inativo" at streak 0), what the shield tolerates, and the three levels
/// with the current one highlighted.
class ShieldCard extends StatelessWidget {
  const new({required this.streak, super.key});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final level = ShieldLevel.forStreak(streak);
    final bodyStyle = textTheme.bodyMedium?.copyWith(
      color: colors.textSecondary,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  level == null ? LucideIcons.shield : LucideIcons.shieldCheck,
                  color: colors.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      level == null
                          ? l10n.habitDetailShieldInactive
                          : l10n.habitDetailShieldActive(level.index + 1),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (level == null)
              Text(l10n.habitDetailShieldInactiveBody, style: bodyStyle)
            else
              Text.rich(_activeBody(l10n, level), style: bodyStyle),
            const SizedBox(height: AppSpacing.lg),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final tile in ShieldLevel.values) ...[
                    if (tile != ShieldLevel.values.first)
                      const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ShieldLevelTile(
                        level: tile,
                        current: tile == level,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The active body with the tolerated misses ("1 dia") in bold.
  static TextSpan _activeBody(AppLocalizations l10n, ShieldLevel level) {
    final days = l10n.habitDetailShieldDays(level.size - 1);
    final text = l10n.habitDetailShieldBody(
      days,
      l10n.habitDetailShieldOrdinal('${level.size}'),
    );
    final start = text.indexOf(days);
    if (start < 0) return TextSpan(text: text);
    return TextSpan(
      children: [
        TextSpan(text: text.substring(0, start)),
        TextSpan(
          text: days,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        TextSpan(text: text.substring(start + days.length)),
      ],
    );
  }
}

/// One shield level: its streak range, "Hábito formado" for the last one,
/// and on which miss the streak resets. The [current] one is highlighted and
/// announced as "nível atual".
class ShieldLevelTile extends StatelessWidget {
  const new({required this.level, required this.current, super.key});

  final ShieldLevel level;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final color = current ? colors.primaryText : colors.textSecondary;

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: current ? colors.primarySoft : colors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: current ? Border.all(color: colors.primary, width: 2) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              switch (level) {
                ShieldLevel.sprouting => l10n.habitDetailShieldRange1,
                ShieldLevel.growing => l10n.habitDetailShieldRange2,
                ShieldLevel.formed => l10n.habitDetailShieldRange3,
              },
              style: textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (level == ShieldLevel.formed)
              Text(
                l10n.habitDetailShieldFormed,
                style: textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.habitDetailShieldResets(level.size),
              style: textTheme.bodySmall?.copyWith(color: color),
            ),
            if (current) Semantics(label: l10n.habitDetailShieldCurrent),
          ],
        ),
      ),
    );
  }
}
