import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

Finder _navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  const ptLabels = ['Hoje', 'Agenda', 'Métricas'];
  const enLabels = ['Today', 'Agenda', 'Metrics'];

  for (final (deviceLocale, expected) in [
    (const Locale('pt', 'BR'), ptLabels),
    (const Locale('en', 'US'), enLabels),
    (const Locale('de', 'DE'), ptLabels),
  ]) {
    testWidgets('device $deviceLocale shows ${expected.join('/')}', (
      tester,
    ) async {
      await pumpHabloomApp(tester, deviceLocale: deviceLocale);

      for (final label in expected) {
        expect(_navLabel(label), findsOneWidget);
      }
    });
  }

  testWidgets('placeholder text follows the locale', (tester) async {
    await pumpHabloomApp(tester, deviceLocale: const Locale('en', 'US'));
    // Today is a real screen since spec 001; Agenda is still a placeholder.
    await tester.tap(find.text('Agenda'));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon.'), findsOneWidget);
    expect(find.text('Em breve por aqui.'), findsNothing);
  });
}
