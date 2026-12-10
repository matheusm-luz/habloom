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

  testWidgets('Metrics text follows the locale', (tester) async {
    await pumpHabloomApp(tester, deviceLocale: const Locale('en', 'US'));
    await tester.tap(_navLabel('Metrics'));
    await tester.pumpAndSettle();
    expect(find.text('Your progress'), findsOneWidget);
    expect(find.text('Seu progresso'), findsNothing);
  });

  group('spec 008 onboarding', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    test('onboardingStepLabel', () {
      expect(pt.onboardingStepLabel(2, 4), 'Passo 2 de 4');
      expect(pt.onboardingStepLabel(3, 3), 'Passo 3 de 3');
      expect(en.onboardingStepLabel(2, 4), 'Step 2 of 4');
    });

    test('the percent sign survives ICU', () {
      expect(pt.onboardingWelcomeTitle, '1% melhor a cada dia');
      expect(en.onboardingWelcomeTitle, '1% better every day');
    });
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

  group('spec 005 strings', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));
    const periods = ['week', 'month', 'year'];
    const counts = [0, 1, 3];

    test('metricsCheckInsSemantics and metricsCheckInsLabel', () {
      for (final l10n in [pt, en]) {
        expect(
          [for (final n in counts) l10n.metricsCheckInsSemantics(n)],
          ['0 check-ins', '1 check-in', '3 check-ins'],
        );
        expect(l10n.metricsCheckInsLabel(0), 'check-ins');
        expect(l10n.metricsCheckInsLabel(1), 'check-in');
        expect(l10n.metricsCheckInsLabel(22), 'check-ins');
      }
    });

    test('metricsHabitStreak', () {
      expect(
        [for (final n in counts) pt.metricsHabitStreak(n)],
        ['sem sequência', 'sequência de 1 dia', 'sequência de 3 dias'],
      );
      expect(
        [for (final n in counts) en.metricsHabitStreak(n)],
        ['no streak', '1-day streak', '3-day streak'],
      );
    });

    test('metricsTrendChange', () {
      expect(pt.metricsTrendChange('up', 1), 'mais 1 ponto');
      expect(pt.metricsTrendChange('up', 3), 'mais 3 pontos');
      expect(pt.metricsTrendChange('down', 1), 'menos 1 ponto');
      expect(pt.metricsTrendChange('down', 3), 'menos 3 pontos');
      expect(pt.metricsTrendChange('flat', 0), 'sem variação');
      expect(en.metricsTrendChange('up', 1), 'up 1 point');
      expect(en.metricsTrendChange('up', 3), 'up 3 points');
      expect(en.metricsTrendChange('down', 1), 'down 1 point');
      expect(en.metricsTrendChange('down', 3), 'down 3 points');
      expect(en.metricsTrendChange('flat', 0), 'no change');
    });

    test('period strings', () {
      expect(
        [for (final p in periods) pt.metricsPeriodTab(p)],
        ['Semana', 'Mês', 'Ano'],
      );
      expect(
        [for (final p in periods) en.metricsPeriodTab(p)],
        ['Week', 'Month', 'Year'],
      );
      expect(
        [for (final p in periods) pt.metricsPeriodName(p)],
        ['semana', 'mês', 'ano'],
      );
      expect(
        [for (final p in periods) pt.metricsTrendLabel(p)],
        [
          'pts vs. semana passada',
          'pts vs. mês anterior',
          'pts vs. ano anterior',
        ],
      );
      expect(
        [for (final p in periods) en.metricsTrendLabel(p)],
        [
          'pts vs. last week',
          'pts vs. previous month',
          'pts vs. previous year',
        ],
      );
      expect(
        [for (final p in periods) pt.metricsTrendComparedTo(p)],
        [
          'em relação à semana passada',
          'em relação ao mês anterior',
          'em relação ao ano anterior',
        ],
      );
      expect(
        [for (final p in periods) en.metricsTrendComparedTo(p)],
        [
          'compared with last week',
          'compared with the previous month',
          'compared with the previous year',
        ],
      );
    });

    test('monthShort', () {
      expect(
        [for (var m = 1; m <= 12; m++) pt.monthShort('m$m')],
        [
          'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', //
          'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
        ],
      );
      expect(
        [for (var m = 1; m <= 12; m++) en.monthShort('m$m')],
        [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
        ],
      );
    });

    test('metricsInsightWeekday and metricsInsightBody', () {
      const days = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
      expect(
        [for (final d in days) pt.metricsInsightWeekday(d)],
        [
          'às segundas',
          'às terças',
          'às quartas',
          'às quintas',
          'às sextas',
          'aos sábados',
          'aos domingos',
        ],
      );
      expect(en.metricsInsightWeekday('fri'), 'on Fridays');
      expect(
        pt.metricsInsightBody('Treinar 30 minutos', 'às sextas'),
        '“Treinar 30 minutos” é o hábito que mais escapa às sextas.',
      );
      expect(
        en.metricsInsightBody('Treinar 30 minutos', 'on Fridays'),
        '“Treinar 30 minutos” is the habit you miss most on Fridays.',
      );
    });
  });

  group('spec 006 reminders', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    test('form placeholders', () {
      expect(pt.habitFormReminderTime('08:00'), 'Horário do lembrete, 08:00');
      expect(en.habitFormReminderTime('08:00'), 'Reminder time, 08:00');
    });

    test('detail subtitle', () {
      expect(
        pt.habitDetailSubtitleReminder('Seg, Qua, Sex', '07:30'),
        'Seg, Qua, Sex · lembrete às 07:30',
      );
      expect(
        en.habitDetailSubtitleReminder('Mon, Wed, Fri', '7:30 AM'),
        'Mon, Wed, Fri · reminder at 7:30 AM',
      );
    });

    test('notification bodies, action and channel', () {
      expect(pt.reminderNotificationBody, 'Hora de cuidar do seu hábito.');
      expect(
        pt.reminderNotificationBodyAtRisk,
        'Sua sequência está em risco. Um check-in hoje salva ela.',
      );
      expect(pt.reminderNotificationMarkDone, 'Marcar como feito');
      expect(pt.reminderChannelName, 'Lembretes de hábitos');
      expect(
        pt.reminderChannelDescription,
        'Avisos no horário que você escolheu para cada hábito.',
      );
      expect(en.reminderNotificationBody, 'Time to tend to your habit.');
      expect(
        en.reminderNotificationBodyAtRisk,
        'Your streak is at risk. A check-in today saves it.',
      );
      expect(en.reminderNotificationMarkDone, 'Mark as done');
      expect(en.reminderChannelName, 'Habit reminders');
      expect(
        en.reminderChannelDescription,
        'Alerts at the time you chose for each habit.',
      );
    });

    test('insight reminder line', () {
      expect(
        pt.metricsInsightSuggestionReminder,
        'Que tal um lembrete nesse dia?',
      );
      expect(
        en.metricsInsightSuggestionReminder,
        'How about a reminder on that day?',
      );
    });
  });

  group('spec 007 backup', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    test('backupLastExport', () {
      expect(
        pt.backupLastExport('3 de nov. de 2026'),
        'Último backup: 3 de nov. de 2026',
      );
      expect(en.backupLastExport('Nov 3, 2026'), 'Last backup: Nov 3, 2026');
    });

    test('backupHabitCount', () {
      expect(pt.backupHabitCount(1), '1 hábito');
      expect(pt.backupHabitCount(4), '4 hábitos');
      expect(pt.backupHabitCount(0), '0 hábitos');
      expect(en.backupHabitCount(1), '1 habit');
      expect(en.backupHabitCount(4), '4 habits');
      expect(en.backupHabitCount(0), '0 habits');
    });

    test('backupCheckInCount', () {
      expect(pt.backupCheckInCount(1), '1 check-in');
      expect(pt.backupCheckInCount(120), '120 check-ins');
      expect(pt.backupCheckInCount(0), '0 check-ins');
      expect(en.backupCheckInCount(1), '1 check-in');
      expect(en.backupCheckInCount(120), '120 check-ins');
    });

    test('backupImportConfirmBody', () {
      expect(
        pt.backupImportConfirmBody(
          '3 de nov. de 2026',
          pt.backupHabitCount(4),
          pt.backupCheckInCount(120),
        ),
        'Backup de 3 de nov. de 2026 com 4 hábitos e 120 check-ins. '
        'Os dados serão mesclados com os deste celular; '
        'o que for mais recente prevalece.',
      );
      expect(
        en.backupImportConfirmBody(
          'Nov 3, 2026',
          en.backupHabitCount(4),
          en.backupCheckInCount(120),
        ),
        'Backup from Nov 3, 2026 with 4 habits and 120 check-ins. '
        "The data will be merged with this phone's; "
        'whatever is most recent wins.',
      );
    });

    test('backupImportSuccess', () {
      expect(
        pt.backupImportSuccess(
          pt.backupHabitCount(4),
          pt.backupCheckInCount(120),
        ),
        'Backup importado: 4 hábitos e 120 check-ins atualizados.',
      );
      expect(
        pt.backupImportSuccess(
          pt.backupHabitCount(1),
          pt.backupCheckInCount(1),
        ),
        'Backup importado: 1 hábito e 1 check-in atualizados.',
      );
      expect(
        en.backupImportSuccess(
          en.backupHabitCount(4),
          en.backupCheckInCount(120),
        ),
        'Backup imported: 4 habits and 120 check-ins updated.',
      );
    });

    test('fixed texts', () {
      expect(pt.backupTitle, 'Backup e dados');
      expect(pt.backupNeverExported, 'Você ainda não exportou seus dados.');
      expect(pt.backupImportUpToDate, 'Seus dados já estavam atualizados.');
      expect(
        pt.backupImportErrorFailed,
        'Não foi possível importar. Tente de novo.',
      );
      expect(en.backupTitle, 'Backup and data');
      expect(en.backupNeverExported, "You haven't exported your data yet.");
      expect(en.backupImportUpToDate, 'Your data was already up to date.');
    });
  });

  group('spec 009 settings and about', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    test('version line', () {
      expect(pt.aboutVersion('1.0.0', 1), 'Versão 1.0.0 (1)');
      expect(en.aboutVersion('1.0.0', 1), 'Version 1.0.0 (1)');
    });

    test('tagline keeps the percent sign', () {
      expect(pt.aboutTagline, '1% melhor a cada dia');
      expect(en.aboutTagline, '1% better every day');
    });

    test('Today header settings button', () {
      expect(pt.todaySettingsButton, 'Configurações');
      expect(en.todaySettingsButton, 'Settings');
    });

    test('fixed texts', () {
      expect(pt.settingsTitle, 'Configurações');
      expect(pt.settingsBackupRow, 'Backup e dados');
      expect(pt.settingsBackupSubtitle, 'Exportar e importar seus hábitos');
      expect(pt.settingsAboutRow, 'Sobre o Habloom');
      expect(pt.aboutTitle, 'Sobre o Habloom');
      expect(pt.aboutPrivacyPolicy, 'Política de privacidade');
      expect(pt.aboutPrivacyPolicyHint, 'Abre no navegador');
      expect(pt.aboutLicenses, 'Licenças de código aberto');
      expect(pt.aboutLinkError, 'Não foi possível abrir o link.');
      expect(en.settingsTitle, 'Settings');
      expect(en.settingsBackupRow, 'Backup and data');
      expect(en.settingsBackupSubtitle, 'Export and import your habits');
      expect(en.settingsAboutRow, 'About Habloom');
      expect(en.aboutTitle, 'About Habloom');
      expect(en.aboutPrivacyPolicy, 'Privacy policy');
      expect(en.aboutPrivacyPolicyHint, 'Opens in the browser');
      expect(en.aboutLicenses, 'Open-source licenses');
      expect(en.aboutLinkError, "Couldn't open the link.");
    });
  });
}
