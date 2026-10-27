import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/domain/today_board.dart';
import 'package:habloom/features/habits/presentation/widgets/at_risk_notice.dart';
import 'package:habloom/features/habits/presentation/widgets/check_toggle.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_card.dart';
import 'package:habloom/features/habits/presentation/widgets/streak_label.dart';
import 'package:habloom/features/streaks/domain/streak_calculator.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  final instant = DateTime.utc(2026, 10);
  final habit = Habit(
    id: 'h1',
    name: 'Ler',
    icon: HabitIcon.reading,
    schedule: const DailySchedule(),
    startDate: LocalDate(2026, 10, 1),
    sortOrder: 0,
    createdAt: instant,
    updatedAt: instant,
  );

  var taps = 0;
  var toggles = 0;
  setUp(() {
    taps = 0;
    toggles = 0;
  });

  Future<void> pumpCard(
    WidgetTester tester, {
    bool doneToday = false,
    StreakStatus streak = StreakStatus.none,
  }) => pumpLocalized(
    tester,
    CustomScrollView(
      slivers: [
        SliverReorderableList(
          itemCount: 1,
          onReorderItem: (_, _) {},
          itemBuilder: (context, index) => HabitCard(
            key: const ValueKey('h1'),
            todayHabit: TodayHabit(
              habit: habit,
              doneToday: doneToday,
              streak: streak,
            ),
            index: index,
            onTap: () => taps++,
            onToggle: () => toggles++,
            onMoveDown: () {},
          ),
        ),
      ],
    ),
  );

  testWidgets('shows the streak label and the toggle', (tester) async {
    await pumpCard(tester, streak: const StreakStatus(streak: 3, best: 3));
    expect(find.byType(StreakLabel), findsOneWidget);
    expect(find.text('3 dias seguidos'), findsOneWidget);
    expect(find.byType(CheckToggle), findsOneWidget);
    expect(find.byType(AtRiskNotice), findsNothing);
  });

  testWidgets('shows the at-risk notice only while at risk', (tester) async {
    await pumpCard(
      tester,
      streak: const StreakStatus(streak: 2, best: 2, missesInRow: 1),
    );
    expect(find.byType(AtRiskNotice), findsOneWidget);
    expect(
      find.text('Sequência em risco: faça hoje para não perder seus 2 dias.'),
      findsOneWidget,
    );
  });

  testWidgets('tapping the circle toggles and does not open the habit', (
    tester,
  ) async {
    await pumpCard(tester);
    await tester.tap(find.byType(CheckToggle));
    await tester.pumpAndSettle();
    expect(toggles, 1);
    expect(taps, 0);
  });

  testWidgets('tapping the name opens the habit', (tester) async {
    await pumpCard(tester);
    await tester.tap(find.text('Ler'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(toggles, 0);
  });

  testWidgets('the card node keeps the move actions; the toggle is separate', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpCard(tester);

    final cardNode = tester.getSemantics(find.text('Ler'));
    final data = cardNode.getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.label, contains('Ler'));
    expect(data.label, contains('Comece hoje sua sequência'));
    expect(
      data.customSemanticsActionIds,
      contains(
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Mover para baixo'),
        ),
      ),
    );

    final toggleNode = tester.getSemantics(find.byType(CheckToggle));
    expect(toggleNode.id, isNot(cardNode.id));
    expect(
      toggleNode,
      matchesSemantics(
        label: 'Marcar como feito: Ler',
        isButton: true,
        hasCheckedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });
}
