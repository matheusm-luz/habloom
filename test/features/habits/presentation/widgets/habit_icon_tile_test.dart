import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  testWidgets('defaults to 44x44 with a 22 dp icon', (tester) async {
    await pumpLocalized(tester, const HabitIconTile(icon: HabitIcon.reading));
    expect(tester.getSize(find.byType(HabitIconTile)), const Size.square(44));
    expect(tester.widget<Icon>(find.byType(Icon)).size, 22);
  });

  testWidgets('size 56 gives a 56x56 tile with a 28 dp icon', (tester) async {
    await pumpLocalized(
      tester,
      const HabitIconTile(icon: HabitIcon.reading, size: 56),
    );
    expect(tester.getSize(find.byType(HabitIconTile)), const Size.square(56));
    expect(tester.widget<Icon>(find.byType(Icon)).size, 28);
  });
}
