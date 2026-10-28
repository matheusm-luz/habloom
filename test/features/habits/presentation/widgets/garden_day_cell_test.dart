import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/widgets/flower_icon.dart';
import 'package:habloom/features/agenda/domain/agenda_page.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  final tapped = <LocalDate>[];

  setUp(tapped.clear);

  GardenDay day(
    int dayOfMonth, {
    int done = 0,
    int total = 5,
    GardenLevel? level = GardenLevel.soil,
    bool isToday = false,
  }) => GardenDay(
    date: LocalDate(2026, 10, dayOfMonth),
    isToday: isToday,
    isFuture: level == null,
    progress: DailyProgress(done: done, total: total),
    level: level,
  );

  Future<void> pump(
    WidgetTester tester,
    GardenDay gardenDay, {
    bool selected = false,
  }) => pumpLocalized(
    tester,
    SizedBox(
      width: 43,
      child: GardenDayCell(
        day: gardenDay,
        selected: selected,
        onTap: tapped.add,
      ),
    ),
  );

  BoxDecoration tile(WidgetTester tester) =>
      tester
              .widget<DecoratedBox>(
                find.descendant(
                  of: find.byType(GardenTile),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .decoration
          as BoxDecoration;

  Finder ringPaint() => find.descendant(
    of: find.byType(GardenDayCell),
    matching: find.byWidgetPredicate(
      (w) => w is CustomPaint && w.foregroundPainter != null,
    ),
  );

  Finder selectedRing() => find.descendant(
    of: find.byType(GardenDayCell),
    matching: find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.position == DecorationPosition.foreground &&
          ((w.decoration as BoxDecoration).border! as Border).top.color ==
              AppColors.textPrimary,
    ),
  );

  group('level look', () {
    for (final (level, done, color, icon) in [
      (GardenLevel.soil, 0, AppColors.gardenSoil, null),
      (GardenLevel.sprout, 1, AppColors.gardenSprout, LucideIcons.sprout),
      (GardenLevel.leaves, 3, AppColors.gardenLeaves, LucideIcons.leaf),
    ]) {
      testWidgets('${level.name}: tint and icon', (tester) async {
        await pump(tester, day(14, done: done, level: level));
        expect(tile(tester).color, color);
        if (icon == null) {
          expect(find.byType(Icon), findsNothing);
        } else {
          expect(find.byIcon(icon), findsOneWidget);
        }
        expect(find.byType(FlowerIcon), findsNothing);
      });
    }

    testWidgets('flower: primary with the flower accent', (tester) async {
      await pump(tester, day(14, done: 5, level: GardenLevel.flower));
      expect(tile(tester).color, AppColors.primary);
      expect(find.byType(FlowerIcon), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('14')).style?.color,
        AppColors.onPrimary,
      );
    });

    testWidgets('future: no fill, thin outline, secondary number', (
      tester,
    ) async {
      await pump(tester, day(20, total: 4, level: null));
      expect(tile(tester).color, isNull);
      final border = tile(tester).border! as Border;
      expect(border.top.color, AppColors.outline);
      expect(border.top.width, 1);
      expect(
        tester.widget<Text>(find.text('20')).style?.color,
        AppColors.textSecondary,
      );
    });
  });

  testWidgets('today has the dashed ring', (tester) async {
    await pump(tester, day(15, isToday: true));
    expect(
      ringPaint(),
      paints..path(color: AppColors.primary, style: PaintingStyle.stroke),
    );
    expect(selectedRing(), findsNothing);
  });

  testWidgets('selected has the solid ring, which wins over today', (
    tester,
  ) async {
    await pump(tester, day(15, isToday: true), selected: true);
    expect(selectedRing(), findsOneWidget);
    expect(ringPaint(), findsNothing);
  });

  testWidgets('a plain day has no ring', (tester) async {
    await pump(tester, day(14));
    expect(selectedRing(), findsNothing);
    expect(ringPaint(), findsNothing);
  });

  group('semantics', () {
    Future<void> expectLabel(
      WidgetTester tester,
      GardenDay gardenDay,
      String label, {
      bool selected = false,
    }) async {
      final handle = tester.ensureSemantics();
      await pump(tester, gardenDay, selected: selected);
      expect(
        tester.getSemantics(find.byType(GardenDayCell)),
        matchesSemantics(
          label: label,
          isButton: true,
          hasSelectedState: true,
          isSelected: selected,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    }

    testWidgets('past day', (tester) async {
      await expectLabel(
        tester,
        day(14, done: 3, level: GardenLevel.leaves),
        'Quarta, 14 de outubro: 3 de 5 hábitos, folhas',
      );
    });

    testWidgets('today, selected', (tester) async {
      await expectLabel(
        tester,
        day(15, done: 1, total: 1, level: GardenLevel.flower, isToday: true),
        'Hoje, Quinta, 15 de outubro: 1 de 1 hábito, flor',
        selected: true,
      );
    });

    testWidgets('no habit', (tester) async {
      await expectLabel(
        tester,
        day(14, total: 0),
        'Quarta, 14 de outubro: nenhum hábito programado',
      );
    });

    testWidgets('future', (tester) async {
      await expectLabel(
        tester,
        day(20, total: 4, level: null),
        'Terça, 20 de outubro: 4 hábitos programados',
      );
    });
  });

  testWidgets('a tap calls onTap with the date', (tester) async {
    await pump(tester, day(14));
    await tester.tap(find.byType(GardenDayCell));
    expect(tapped, [LocalDate(2026, 10, 14)]);
  });

  testWidgets('the target is the full column × 52 dp, no overflow', (
    tester,
  ) async {
    await pump(tester, day(14, done: 5, level: GardenLevel.flower));
    expect(tester.getSize(find.byType(GardenDayCell)), const Size(43, 52));
    expect(
      tester.getSize(
        find.descendant(
          of: find.byType(GardenDayCell),
          matching: find.byType(InkResponse),
        ),
      ),
      const Size(43, 52),
    );
    expect(tester.takeException(), isNull);
  });
}
