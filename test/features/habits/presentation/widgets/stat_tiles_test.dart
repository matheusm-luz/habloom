import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
