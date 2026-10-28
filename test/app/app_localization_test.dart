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
    // Today and Agenda are real screens (specs 001, 004); Metrics is still
    // a placeholder.
    await tester.tap(_navLabel('Metrics'));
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

  group('spec 003 strings', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    final plurals =
        <(String, String Function(AppLocalizations, int), List<String>)>[
          (
            'habitDetailStreakCount',
            (l, n) => l.habitDetailStreakCount(n),
            ['1 dia', '3 dias', '1 day', '3 days'],
          ),
          (
            'habitDetailStreakRecordLine',
            (l, n) => l.habitDetailStreakRecordLine(n),
            [
              'seguidos · recorde: 1 dia',
              'seguidos · recorde: 3 dias',
              'in a row · best: 1 day',
              'in a row · best: 3 days',
            ],
          ),
          (
            'habitDetailRecord',
            (l, n) => l.habitDetailRecord(n),
            [
              'Recorde: 1 dia',
              'Recorde: 3 dias',
              'Best: 1 day',
              'Best: 3 days',
            ],
          ),
          (
            'habitDetailShieldDays',
            (l, n) => l.habitDetailShieldDays(n),
            ['1 dia', '3 dias', '1 day', '3 days'],
          ),
          (
            'habitDetailShieldResets',
            (l, n) => l.habitDetailShieldResets(n),
            [
              'zera com 1 falta',
              'zera com 3 faltas',
              'resets after 1 miss',
              'resets after 3 misses',
            ],
          ),
          (
            'habitDetailStatDoneLabel',
            (l, n) => l.habitDetailStatDoneLabel(n),
            ['vez feito', 'vezes feito', 'time done', 'times done'],
          ),
          (
            'habitDetailStatDaysLabel',
            (l, n) => l.habitDetailStatDaysLabel(n),
            [
              'dia desde o início',
              'dias desde o início',
              'day since start',
              'days since start',
            ],
          ),
          (
            'habitDetailBarSemantics',
            (l, n) => l.habitDetailBarSemantics('13/10', n),
            [
              'Semana de 13/10: 1 dia cumprido',
              'Semana de 13/10: 3 dias cumpridos',
              'Week of 13/10: 1 day done',
              'Week of 13/10: 3 days done',
            ],
          ),
        ];

    for (final (key, format, expected) in plurals) {
      test(key, () {
        expect([
          format(pt, 1),
          format(pt, 3),
          format(en, 1),
          format(en, 3),
        ], expected);
      });
    }

    test('no singular noun with a plural count', () {
      for (final (_, format, _) in plurals) {
        for (final l in [pt, en]) {
          final text = format(l, 1);
          expect(text, isNot(contains('1 dias')));
          expect(text, isNot(contains('1 vezes')));
          expect(text, isNot(contains('1 days')));
        }
      }
    });

    test('counts that can be 0 do not read as 1 in pt', () {
      expect(
        pt.habitDetailBarSemantics('13/10', 0),
        'Semana de 13/10: 0 dias cumpridos',
      );
      expect(
        en.habitDetailBarSemantics('13/10', 0),
        'Week of 13/10: 0 days done',
      );
      expect(pt.habitDetailStatDoneLabel(0), 'vezes feito');
      expect(en.habitDetailStatDoneLabel(0), 'times done');
    });

    test('habitDetailShieldOrdinal', () {
      expect(
        [
          for (final n in ['2', '3', '4']) pt.habitDetailShieldOrdinal(n),
        ],
        ['2º', '3º', '4º'],
      );
      expect(
        [
          for (final n in ['2', '3', '4']) en.habitDetailShieldOrdinal(n),
        ],
        ['2nd', '3rd', '4th'],
      );
    });

    test('dateLong', () {
      expect(pt.dateLong('Quarta', 15, 'outubro'), 'Quarta, 15 de outubro');
      expect(en.dateLong('Wednesday', 15, 'October'), 'Wednesday, October 15');
    });

    test('habitDetailWeekDateFormat', () {
      expect(pt.habitDetailWeekDateFormat, 'dd/MM');
      expect(en.habitDetailWeekDateFormat, 'MM/dd');
    });
  });

  group('spec 004 agenda strings', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    test('agendaCellProgress', () {
      expect(
        pt.agendaCellProgress('Quarta, 14 de outubro', 1, 1, 'flor'),
        'Quarta, 14 de outubro: 1 de 1 hábito, flor',
      );
      expect(
        pt.agendaCellProgress('Quarta, 14 de outubro', 3, 5, 'folhas'),
        'Quarta, 14 de outubro: 3 de 5 hábitos, folhas',
      );
      expect(
        en.agendaCellProgress('Wednesday, October 14', 0, 1, 'soil'),
        'Wednesday, October 14: 0 of 1 habit, soil',
      );
      expect(
        en.agendaCellProgress('Wednesday, October 14', 3, 5, 'leaves'),
        'Wednesday, October 14: 3 of 5 habits, leaves',
      );
    });

    test('agendaCellScheduled and agendaCellNoHabits', () {
      expect(pt.agendaCellScheduled('D', 1), 'D: 1 hábito programado');
      expect(pt.agendaCellScheduled('D', 4), 'D: 4 hábitos programados');
      expect(en.agendaCellScheduled('D', 1), 'D: 1 habit scheduled');
      expect(en.agendaCellScheduled('D', 4), 'D: 4 habits scheduled');
      expect(pt.agendaCellNoHabits('D'), 'D: nenhum hábito programado');
      expect(en.agendaCellNoHabits('D'), 'D: no habits scheduled');
    });

    test('agendaDayScheduled', () {
      expect(
        [pt.agendaDayScheduled(1), pt.agendaDayScheduled(3)],
        ['1 programado', '3 programados'],
      );
      expect(
        [en.agendaDayScheduled(1), en.agendaDayScheduled(3)],
        ['1 scheduled', '3 scheduled'],
      );
    });

    test('agendaFloweredDays', () {
      expect(
        [
          for (final n in [0, 1, 7]) pt.agendaFloweredDays(n, 'outubro'),
        ],
        [
          'Nenhum dia florido em outubro ainda',
          '1 dia florido em outubro',
          '7 dias floridos em outubro',
        ],
      );
      expect(
        [
          for (final n in [0, 1, 7]) en.agendaFloweredDays(n, 'October'),
        ],
        [
          'No days in bloom in October yet',
          '1 day in bloom in October',
          '7 days in bloom in October',
        ],
      );
    });

    test('no singular noun with a plural count', () {
      for (final l in [pt, en]) {
        for (final text in [
          l.agendaCellProgress('D', 1, 1, ''),
          l.agendaCellScheduled('D', 1),
          l.agendaDayScheduled(1),
          l.agendaFloweredDays(0, 'm'),
          l.agendaFloweredDays(1, 'm'),
        ]) {
          expect(text, isNot(contains('1 dias')));
          expect(text, isNot(contains('0 dia ')));
          expect(text, isNot(contains('1 days')));
          expect(text, isNot(contains('1 hábitos')));
          expect(text, isNot(contains('1 habits')));
        }
      }
    });

    test('agendaLevelLegend and agendaLevelName', () {
      const levels = ['soil', 'sprout', 'leaves', 'flower'];
      expect(
        [for (final l in levels) pt.agendaLevelLegend(l)],
        ['Terra', 'Broto', 'Folhas', 'Flor'],
      );
      expect(
        [for (final l in levels) en.agendaLevelLegend(l)],
        ['Soil', 'Sprout', 'Leaves', 'Flower'],
      );
      expect(
        [for (final l in levels) pt.agendaLevelName(l)],
        ['terra', 'broto', 'folhas', 'flor'],
      );
      expect(
        [for (final l in levels) en.agendaLevelName(l)],
        ['soil', 'sprout', 'leaves', 'flower'],
      );
    });

    test('agendaDayMonth and agendaToday', () {
      expect(pt.agendaDayMonth(15, 'outubro'), '15 de outubro');
      expect(en.agendaDayMonth(15, 'October'), 'October 15');
      expect(pt.agendaToday('15 de outubro'), 'Hoje, 15 de outubro');
      expect(en.agendaToday('October 15'), 'Today, October 15');
    });
  });
}
