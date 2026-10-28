import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/widgets/flame_icon.dart';
import 'package:habloom/features/habits/presentation/widgets/detail_streak_card.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  testWidgets('AC3: streak 35, best 41', (tester) async {
    await pumpLocalized(tester, const DetailStreakCard(streak: 35, best: 41));
    expect(find.text('35 dias'), findsOneWidget);
    expect(find.text('seguidos · recorde: 41 dias'), findsOneWidget);
    expect(find.byType(FlameIcon), findsOneWidget);
    expect(tester.getSize(find.byType(FlameIcon)), const Size.square(64));
  });

  testWidgets('AC3: streak 1, best 1', (tester) async {
    await pumpLocalized(tester, const DetailStreakCard(streak: 1, best: 1));
    expect(find.text('1 dia'), findsOneWidget);
    expect(find.text('seguidos · recorde: 1 dia'), findsOneWidget);
  });

  testWidgets('AC3: streak 0, best 5', (tester) async {
    await pumpLocalized(tester, const DetailStreakCard(streak: 0, best: 5));
    expect(find.text('Comece hoje sua sequência'), findsOneWidget);
    expect(find.text('Recorde: 5 dias'), findsOneWidget);
    expect(find.byType(FlameIcon), findsNothing);
  });

  testWidgets('AC3: streak 0, best 0 has no record line', (tester) async {
    await pumpLocalized(tester, const DetailStreakCard(streak: 0, best: 0));
    expect(find.text('Comece hoje sua sequência'), findsOneWidget);
    expect(find.textContaining('Recorde'), findsNothing);
  });

  testWidgets('one merged screen reader label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpLocalized(tester, const DetailStreakCard(streak: 35, best: 41));
    expect(
      find.bySemanticsLabel('Sequência: 35 dias seguidos. Recorde: 41 dias.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('35 dias'), findsNothing);
    handle.dispose();
  });
}
