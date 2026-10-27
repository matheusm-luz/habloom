import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/core/widgets/flame_icon.dart';
import 'package:habloom/features/habits/presentation/widgets/streak_label.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  testWidgets('0: invitation, muted, no flame', (tester) async {
    await pumpLocalized(tester, const StreakLabel(streak: 0));
    expect(find.text('Comece hoje sua sequência'), findsOneWidget);
    expect(find.byType(FlameIcon), findsNothing);
    final text = tester.widget<Text>(find.text('Comece hoje sua sequência'));
    expect(text.style?.color, AppColors.textSecondary);
  });

  testWidgets('1: "1 dia seguido" with the flame', (tester) async {
    await pumpLocalized(tester, const StreakLabel(streak: 1));
    expect(find.text('1 dia seguido'), findsOneWidget);
    expect(find.byType(FlameIcon), findsOneWidget);
  });

  testWidgets('12: "12 dias seguidos" with the flame', (tester) async {
    await pumpLocalized(tester, const StreakLabel(streak: 12));
    expect(find.text('12 dias seguidos'), findsOneWidget);
    expect(find.byType(FlameIcon), findsOneWidget);
    final text = tester.widget<Text>(find.text('12 dias seguidos'));
    expect(text.style?.color, AppColors.flameText);
  });

  testWidgets('en-US', (tester) async {
    await pumpLocalized(
      tester,
      const Column(
        children: [
          StreakLabel(streak: 0),
          StreakLabel(streak: 1),
          StreakLabel(streak: 3),
        ],
      ),
      locale: const Locale('en'),
    );
    expect(find.text('Start your streak today'), findsOneWidget);
    expect(find.text('1 day in a row'), findsOneWidget);
    expect(find.text('3 days in a row'), findsOneWidget);
  });
}
