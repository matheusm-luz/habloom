import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_card.dart';

import 'pump_app.dart';

/// Taps the body of [name]'s card on Today (not its check circle) and waits
/// for Habit detail.
Future<void> openDetail(WidgetTester tester, String name) async {
  await tester.tap(
    find.descendant(of: find.byType(HabitCard), matching: find.text(name)),
  );
  await settle(tester);
}

/// On Habit detail, taps "Editar" and waits for Edit habit.
Future<void> tapEdit(WidgetTester tester) async {
  await tester.tap(find.text('Editar'));
  await settle(tester);
}

/// On Habit detail, taps "Voltar" and waits for the previous screen.
Future<void> tapBack(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Voltar'));
  await settle(tester);
}
