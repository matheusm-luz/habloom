import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The check circle of a habit card: an outline when not done, filled
/// primary with a check mark when done. A 48×48 target around a 44 dp
/// circle. Screen readers get a toggle button ("Marcar como feito: Ler" /
/// "Desmarcar: Ler") with its checked state.
///
/// A tap gives a light haptic, then calls [onToggle]. The circle itself is
/// a [CheckCircle].
class CheckToggle extends StatelessWidget {
  const new({
    required this.checked,
    required this.habitName,
    required this.onToggle,
    super.key,
  });

  final bool checked;
  final String habitName;
  final VoidCallback onToggle;

  void _handleTap() {
    unawaited(HapticFeedback.lightImpact());
    onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      button: true,
      checked: checked,
      label: checked
          ? l10n.habitCheckInUnmark(habitName)
          : l10n.habitCheckInMark(habitName),
      onTap: _handleTap,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSizes.minTouchTarget,
        child: Center(
          child: InkResponse(
            onTap: _handleTap,
            radius: AppSizes.minTouchTarget / 2,
            child: CheckCircle(checked: checked),
          ),
        ),
      ),
    );
  }
}

/// The 44 dp check circle without a target or semantics: an outline when
/// not done ([muted]: the lighter `outlineStrong` outline of a state that
/// does not apply yet), filled primary with a check mark when done. The
/// change animates, unless the platform asks to disable animations.
class CheckCircle extends StatelessWidget {
  const new({required this.checked, this.muted = false, super.key});

  final bool checked;
  final bool muted;

  static const double _circleSize = 44;
  static const double _borderWidth = 2;
  static const double _iconSize = 22;
  static const Duration _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    final animate = !MediaQuery.disableAnimationsOf(context);
    final outline = muted ? colors.outlineStrong : colors.checkOutline;
    return AnimatedContainer(
      duration: animate ? _duration : Duration.zero,
      curve: Curves.easeOut,
      width: _circleSize,
      height: _circleSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? colors.primary : colors.surface,
        border: Border.all(
          color: checked ? colors.primary : outline,
          width: _borderWidth,
        ),
      ),
      child: checked
          ? Icon(LucideIcons.check, size: _iconSize, color: colors.onPrimary)
          : null,
    );
  }
}
