import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/features/habits/presentation/widgets/stat_tiles.dart';
import 'package:habloom/features/metrics/domain/habit_stats.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  testWidgets('shows the three stats', (tester) async {
    await pumpLocalized(
      tester,
      const StatTiles(
        stats: HabitStats(
          completionPercent: 92,
          timesDone: 118,
          daysSinceStart: 128,
        ),
      ),
    );
    expect(find.text('92%'), findsOneWidget);
    expect(find.text('conclusão'), findsOneWidget);
    expect(find.text('118'), findsOneWidget);
    expect(find.text('vezes feito'), findsOneWidget);
    expect(find.text('128'), findsOneWidget);
    expect(find.text('dias desde o início'), findsOneWidget);
  });

  testWidgets('no counted day shows a dash', (tester) async {
    await pumpLocalized(
      tester,
      const StatTiles(
        stats: HabitStats(
          completionPercent: null,
          timesDone: 0,
          daysSinceStart: 1,
        ),
      ),
    );
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('singular labels at 1', (tester) async {
    await pumpLocalized(
      tester,
      const StatTiles(
        stats: HabitStats(
          completionPercent: 100,
          timesDone: 1,
          daysSinceStart: 1,
        ),
      ),
    );
    expect(find.text('vez feito'), findsOneWidget);
    expect(find.text('dia desde o início'), findsOneWidget);
  });

  testWidgets('the three tiles share the width equally', (tester) async {
    await pumpLocalized(
      tester,
      const SizedBox(
        width: 360,
        child: StatTiles(
          stats: HabitStats(
            completionPercent: 92,
            timesDone: 118,
            daysSinceStart: 128,
          ),
        ),
      ),
    );
    final widths = {
      for (final tile in tester.widgetList(find.byType(StatTile)))
        tester.getSize(find.byWidget(tile)).width,
    };
    expect(widths, hasLength(1));
  });

  group('StatTile', () {
    Color? textColor(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style?.color;

    testWidgets('emphasized fills with primary, without a border', (
      tester,
    ) async {
      await pumpLocalized(
        tester,
        const StatTile(value: '92%', label: 'média geral', emphasized: true),
      );
      final card = tester.widget<Card>(find.byType(Card));
      expect(card.color, AppColors.primary);
      expect((card.shape! as RoundedRectangleBorder).side, BorderSide.none);
      expect(textColor(tester, '92%'), AppColors.onPrimary);
      expect(textColor(tester, 'média geral'), AppColors.onPrimary);
    });

    testWidgets('defaults keep the card theme and muted label', (tester) async {
      await pumpLocalized(
        tester,
        const StatTile(value: '22', label: 'check-ins'),
      );
      final card = tester.widget<Card>(find.byType(Card));
      expect(card.color, isNull);
      expect(card.shape, isNull);
      expect(textColor(tester, 'check-ins'), AppColors.textSecondary);
      expect(find.bySemanticsLabel('22\ncheck-ins'), findsOneWidget);
    });

    testWidgets('semanticsLabel replaces the merged text', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpLocalized(
        tester,
        const StatTile(
          value: '92%',
          label: 'média geral',
          semanticsLabel: 'Média geral: 92%',
        ),
      );
      expect(find.bySemanticsLabel('Média geral: 92%'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('média geral')), findsNothing);
      handle.dispose();
    });
  });
}
