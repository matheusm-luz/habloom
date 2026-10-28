import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/widgets/flower_icon.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_legend.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  testWidgets('four entries with their swatch', (tester) async {
    await pumpLocalized(tester, const GardenLegend());
    for (final label in ['Terra', 'Broto', 'Folhas', 'Flor']) {
      expect(find.text(label), findsOneWidget);
    }
    expect([
      for (final tile in tester.widgetList<GardenTile>(find.byType(GardenTile)))
        tile.level,
    ], GardenLevel.values);
    expect(find.byIcon(LucideIcons.sprout), findsOneWidget);
    expect(find.byIcon(LucideIcons.leaf), findsOneWidget);
    expect(find.byType(FlowerIcon), findsOneWidget);
  });

  testWidgets('en-US labels', (tester) async {
    await pumpLocalized(
      tester,
      const GardenLegend(),
      locale: const Locale('en'),
    );
    for (final label in ['Soil', 'Sprout', 'Leaves', 'Flower']) {
      expect(find.text(label), findsOneWidget);
    }
  });
}
