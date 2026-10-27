import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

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

  group('spec 002 plurals', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    test('habitStreakDays', () {
      expect(pt.habitStreakDays(1), '1 dia seguido');
      expect(pt.habitStreakDays(3), '3 dias seguidos');
      expect(en.habitStreakDays(1), '1 day in a row');
      expect(en.habitStreakDays(3), '3 days in a row');
    });

    test('todayProgressRemaining', () {
      expect(
        pt.todayProgressRemaining(1),
        'Falta 1 hábito para completar o dia.',
      );
      expect(
        pt.todayProgressRemaining(3),
        'Faltam 3 hábitos para completar o dia.',
      );
      expect(en.todayProgressRemaining(1), '1 habit left to complete the day.');
      expect(
        en.todayProgressRemaining(3),
        '3 habits left to complete the day.',
      );
    });

    test('todayProgressSemantics', () {
      expect(
        pt.todayProgressSemantics(0, 1),
        'Progresso do dia: 0 de 1 hábito feito',
      );
      expect(
        pt.todayProgressSemantics(0, 3),
        'Progresso do dia: 0 de 3 hábitos feitos',
      );
      expect(
        pt.todayProgressSemantics(2, 5),
        'Progresso do dia: 2 de 5 hábitos feitos',
      );
      expect(
        en.todayProgressSemantics(1, 1),
        "Today's progress: 1 of 1 habit done",
      );
      expect(
        en.todayProgressSemantics(0, 3),
        "Today's progress: 0 of 3 habits done",
      );
    });

    test('todayProgressValue', () {
      expect(pt.todayProgressValue(2, 5), '2/5');
      expect(en.todayProgressValue(2, 5), '2/5');
    });

    test('habitAtRiskLastChance', () {
      expect(
        pt.habitAtRiskLastChance(1),
        'Sequência em risco: faça hoje para não perder seu 1 dia.',
      );
      expect(
        pt.habitAtRiskLastChance(3),
        'Sequência em risco: faça hoje para não perder seus 3 dias.',
      );
      expect(
        en.habitAtRiskLastChance(1),
        'Streak at risk: do it today to keep your 1-day streak.',
      );
      expect(
        en.habitAtRiskLastChance(3),
        'Streak at risk: do it today to keep your 3-day streak.',
      );
    });

    test('habitAtRiskProtect', () {
      expect(
        pt.habitAtRiskProtect(1),
        'Sequência em risco: você perdeu o último dia. '
        'Faça hoje para proteger seu 1 dia.',
      );
      expect(
        pt.habitAtRiskProtect(3),
        'Sequência em risco: você perdeu o último dia. '
        'Faça hoje para proteger seus 3 dias.',
      );
      expect(
        en.habitAtRiskProtect(1),
        'Streak at risk: you missed the last day. '
        'Do it today to protect your 1-day streak.',
      );
      expect(
        en.habitAtRiskProtect(3),
        'Streak at risk: you missed the last day. '
        'Do it today to protect your 3-day streak.',
      );
    });

    test('check-in labels', () {
      expect(pt.habitCheckInMark('Ler'), 'Marcar como feito: Ler');
      expect(pt.habitCheckInUnmark('Ler'), 'Desmarcar: Ler');
      expect(en.habitCheckInMark('Read'), 'Mark as done: Read');
      expect(en.habitCheckInUnmark('Read'), 'Unmark: Read');
    });
  });
}
