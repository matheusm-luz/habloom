import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/widgets/flower_icon.dart';
// The Agenda's garden values; another feature's `domain/` is allowed
// (AGENTS.md rule 4).
import 'package:habloom/features/agenda/domain/agenda_page.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// One date of the garden calendar: a target as wide as its column and
/// [height] tall, with the [GardenTile] inset. Today has a dashed `primary`
/// ring and the selected date a solid `textPrimary` ring (which wins), both
/// outside the tile so they also show on a flower day.
///
/// Screen readers get a button labelled with the date, progress and level,
/// e.g. "Quarta, 14 de outubro: 3 de 5 hábitos, folhas".
class GardenDayCell extends StatelessWidget {
  const new({
    required this.day,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final GardenDay day;
  final bool selected;
  final ValueChanged<LocalDate> onTap;

  static const double height = 52;

  /// Ring width plus the gap between ring and tile.
  static const double _ringSpace = 4;
  static const double _ringWidth = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    const ringRadius = BorderRadius.all(
      Radius.circular(AppRadius.sm + _ringSpace),
    );

    Widget content = Padding(
      padding: const EdgeInsets.all(_ringSpace),
      child: GardenTile(level: day.level, dayNumber: day.date.day),
    );
    if (selected) {
      content = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: ringRadius,
          border: Border.all(color: colors.textPrimary, width: _ringWidth),
        ),
        child: content,
      );
    } else if (day.isToday) {
      content = CustomPaint(
        foregroundPainter: _DashedRingPainter(
          color: colors.primary,
          width: _ringWidth,
          radius: AppRadius.sm + _ringSpace,
        ),
        child: content,
      );
    }

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: semanticsLabel(l10n, day),
      onTap: () => onTap(day.date),
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: InkResponse(
          onTap: () => onTap(day.date),
          containedInkWell: true,
          highlightShape: BoxShape.rectangle,
          borderRadius: ringRadius,
          excludeFromSemantics: true,
          child: content,
        ),
      ),
    );
  }

  /// "Quarta, 14 de outubro: 3 de 5 hábitos, folhas", prefixed "Hoje, " for
  /// today; "…: nenhum hábito programado" with no habit; "…: 4 hábitos
  /// programados" for a future date.
  static String semanticsLabel(AppLocalizations l10n, GardenDay day) {
    final long = longDate(l10n, day.date);
    final date = day.isToday ? l10n.agendaToday(long) : long;
    final progress = day.progress;
    final level = day.level;
    if (progress.total == 0) return l10n.agendaCellNoHabits(date);
    if (level == null) return l10n.agendaCellScheduled(date, progress.total);
    return l10n.agendaCellProgress(
      date,
      progress.done,
      progress.total,
      l10n.agendaLevelName(level.name),
    );
  }
}

/// A garden tile in a level's look: `soil`, `sprout` and `leaves` tints with
/// no icon / a sprout / a leaf, `flower` the strong green with the flower
/// accent; `null` (a future date) has no fill and a thin outline. Shows
/// [dayNumber] above the icon when given. Decorative.
class GardenTile extends StatelessWidget {
  const new({required this.level, this.dayNumber, super.key});

  final GardenLevel? level;
  final int? dayNumber;

  static const double _iconSize = 14;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    final (fill, foreground) = switch (level) {
      GardenLevel.soil => (colors.gardenSoil, colors.textSecondary),
      GardenLevel.sprout => (colors.gardenSprout, colors.primaryText),
      GardenLevel.leaves => (colors.gardenLeaves, colors.primaryText),
      GardenLevel.flower => (colors.primary, colors.onPrimary),
      null => (null, colors.textSecondary),
    };
    final Widget? icon = switch (level) {
      GardenLevel.sprout => Icon(
        LucideIcons.sprout,
        size: _iconSize,
        color: foreground,
      ),
      GardenLevel.leaves => Icon(
        LucideIcons.leaf,
        size: _iconSize,
        color: foreground,
      ),
      GardenLevel.flower => const FlowerIcon(size: _iconSize),
      GardenLevel.soil || null => null,
    };
    final number = dayNumber;

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: level == null ? Border.all(color: colors.outline) : null,
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (number != null)
                  Text(
                    '$number',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (number != null && icon != null) const SizedBox(height: 1),
                ?icon,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A dashed rounded-rectangle ring drawn inside the bounds.
class _DashedRingPainter extends CustomPainter {
  const new({required this.color, required this.width, required this.radius});

  final Color color;
  final double width;
  final double radius;

  static const double _dash = 4;
  static const double _gap = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final ring = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius - width / 2)),
      );
    final dashes = Path();
    for (final metric in ring.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        dashes.addPath(metric.extractPath(at, at + _dash), Offset.zero);
      }
    }
    canvas.drawPath(
      dashes,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_DashedRingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.width != width ||
      oldDelegate.radius != radius;
}
