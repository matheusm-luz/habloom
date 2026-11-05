import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/features/backup/presentation/backup_screen.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';

import '../helpers/pump_app.dart';

void main() {
  test('the backup route lives under Today', () {
    expect(AppRoutes.backup, '/today/backup');
  });

  testWidgets('/today/backup shows the backup screen on the root navigator', (
    tester,
  ) async {
    final container = await pumpHabloomApp(tester);

    unawaited(container.read(routerProvider).push(AppRoutes.backup));
    await settle(tester);

    expect(find.byType(BackupScreen), findsOneWidget);
    // On the root navigator, it covers the bottom bar.
    expect(find.byType(NavigationBar), findsNothing);
    final navigator = tester.state<NavigatorState>(
      find.ancestor(
        of: find.byType(BackupScreen),
        matching: find.byType(Navigator),
      ),
    );
    expect(navigator, rootNavigatorKey.currentState);
  });

  testWidgets('habit routes under /today still resolve', (tester) async {
    final container = await pumpHabloomApp(tester);

    unawaited(container.read(routerProvider).push(AppRoutes.newHabit));
    await settle(tester);

    expect(find.byType(HabitFormScreen), findsOneWidget);
    expect(find.byType(BackupScreen), findsNothing);
  });
}
