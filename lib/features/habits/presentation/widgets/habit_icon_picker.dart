import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The icon grid of the habit form: 6 columns of 48 dp toggle buttons, each
/// named for screen readers ("Caminhada") with its selected state.
class HabitIconPicker extends StatelessWidget {
  const new({required this.selected, required this.onSelected, super.key});

  final HabitIcon selected;
  final ValueChanged<HabitIcon> onSelected;

  static const int _columns = 6;
  static const double _gap = AppSpacing.sm;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final cellWidth =
          (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
      return Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (final icon in HabitIcon.values)
            SizedBox(
              width: cellWidth,
              height: AppSizes.minTouchTarget,
              child: _IconToggle(
                icon: icon,
                selected: icon == selected,
                onTap: () => onSelected(icon),
              ),
            ),
        ],
      );
    },
  );
}

class _IconToggle extends StatelessWidget {
  const new({required this.icon, required this.selected, required this.onTap});

  final HabitIcon icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      side: selected
          ? BorderSide(color: colors.primary, width: 2)
          : BorderSide(color: colors.outlineStrong),
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        label: icon.label(AppLocalizations.of(context)),
        child: Material(
          color: selected ? colors.primary : colors.surface,
          shape: shape,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            child: Icon(
              icon.iconData,
              color: selected ? colors.surface : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
