// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Habloom';

  @override
  String get navToday => 'Hoje';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navMetrics => 'Métricas';

  @override
  String get placeholderComingSoon => 'Em breve por aqui.';

  @override
  String get todayGreetingMorning => 'Bom dia';

  @override
  String get todayGreetingAfternoon => 'Boa tarde';

  @override
  String get todayGreetingEvening => 'Boa noite';

  @override
  String todayHeaderDate(String weekday, int day, String month) {
    return '$weekday, $day de $month';
  }

  @override
  String weekdayLong(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Segunda',
      'tue': 'Terça',
      'wed': 'Quarta',
      'thu': 'Quinta',
      'fri': 'Sexta',
      'sat': 'Sábado',
      'sun': 'Domingo',
      'other': 'Dia',
    });
    return '$_temp0';
  }

  @override
  String weekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Seg',
      'tue': 'Ter',
      'wed': 'Qua',
      'thu': 'Qui',
      'fri': 'Sex',
      'sat': 'Sáb',
      'sun': 'Dom',
      'other': 'Dia',
    });
    return '$_temp0';
  }

  @override
  String weekdayLetter(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'S',
      'tue': 'T',
      'wed': 'Q',
      'thu': 'Q',
      'fri': 'S',
      'sat': 'S',
      'sun': 'D',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get todayHabitsTitle => 'Seus hábitos';

  @override
  String todayOtherDays(int count) {
    return 'Outros dias ($count)';
  }

  @override
  String todayArchived(int count) {
    return 'Arquivados ($count)';
  }

  @override
  String get todayFooter => '1% melhor por dia = 37× melhor em um ano.';

  @override
  String get todayAddHabit => 'Adicionar novo hábito';

  @override
  String get todayEmptyTitle => 'Nenhum hábito ainda';

  @override
  String get todayEmptyBody =>
      'Comece pequeno: crie seu primeiro hábito e veja ele crescer.';

  @override
  String get todayFreeDayTitle => 'Dia livre';

  @override
  String get todayFreeDayBody => 'Nenhum hábito programado para hoje.';

  @override
  String get habitMoveUp => 'Mover para cima';

  @override
  String get habitMoveDown => 'Mover para baixo';

  @override
  String get scheduleEveryDay => 'Todos os dias';

  @override
  String get scheduleSpecificDays => 'Dias específicos';

  @override
  String get habitFormNewTitle => 'Novo hábito';

  @override
  String get habitFormEditTitle => 'Editar hábito';

  @override
  String get habitFormClose => 'Fechar';

  @override
  String get habitFormNameLabel => 'Qual hábito você quer construir?';

  @override
  String get habitFormNameHint => 'Ex.: Caminhar 15 minutos';

  @override
  String get habitFormNameHelper =>
      'Dica: comece pequeno. Um passo fácil todo dia vale mais que um grande de vez em quando.';

  @override
  String get habitFormNameError => 'Dê um nome ao seu hábito.';

  @override
  String habitFormNameCounter(int length, int max) {
    return '$length/$max';
  }

  @override
  String get habitFormIconLabel => 'Ícone';

  @override
  String get habitFormFrequencyLabel => 'Frequência';

  @override
  String get habitFormWeekdaysError => 'Escolha pelo menos um dia.';

  @override
  String get habitFormReminderLabel => 'Lembrete';

  @override
  String get habitFormReminderSwitch => 'Ativar lembrete';

  @override
  String get habitFormReminderOff => 'Sem lembrete';

  @override
  String get habitFormReminderHelper => 'Nos dias programados do hábito.';

  @override
  String habitFormReminderTime(String time) {
    return 'Horário do lembrete, $time';
  }

  @override
  String get habitFormReminderPermissionHint =>
      'As notificações estão desativadas. Sem elas, o lembrete não aparece.';

  @override
  String get habitFormReminderPermissionAllow => 'Permitir';

  @override
  String get habitFormReminderPermissionSettings => 'Abrir configurações';

  @override
  String get habitFormStreakInfo =>
      'Sua sequência começa no primeiro check-in. Com 21 dias seguidos você ganha um escudo extra contra dias ruins.';

  @override
  String get habitFormCreate => 'Criar hábito';

  @override
  String get habitFormSave => 'Salvar';

  @override
  String get habitFormArchive => 'Arquivar hábito';

  @override
  String get habitFormRestore => 'Restaurar hábito';

  @override
  String get habitFormDelete => 'Excluir hábito';

  @override
  String get habitDeleteTitle => 'Excluir hábito?';

  @override
  String get habitDeleteBody =>
      'Esse hábito e todo o histórico dele vão sumir do app. Essa ação não pode ser desfeita.';

  @override
  String get habitDeleteConfirm => 'Excluir';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get habitDiscardTitle => 'Descartar alterações?';

  @override
  String get habitDiscardConfirm => 'Descartar';

  @override
  String get habitArchivedSnackbar => 'Hábito arquivado';

  @override
  String get commonUndo => 'Desfazer';

  @override
  String habitIconLabel(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'walk': 'Caminhada',
      'water': 'Água',
      'workout': 'Treino',
      'cycling': 'Ciclismo',
      'food': 'Alimentação',
      'health': 'Saúde',
      'meditation': 'Meditação',
      'mind': 'Mente',
      'sleep': 'Sono',
      'wakeUp': 'Acordar cedo',
      'journal': 'Diário',
      'medication': 'Remédio',
      'reading': 'Leitura',
      'study': 'Estudo',
      'languages': 'Idiomas',
      'coding': 'Programação',
      'music': 'Música',
      'art': 'Arte',
      'savings': 'Poupar',
      'finances': 'Finanças',
      'cleaning': 'Limpeza',
      'plants': 'Plantas',
      'home': 'Casa',
      'wellbeing': 'Bem-estar',
      'other': 'Ícone',
    });
    return '$_temp0';
  }

  @override
  String get todayCheckHint => 'Toque no círculo para marcar';

  @override
  String todayProgressValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayProgressSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Progresso do dia: $done de $total hábitos feitos',
      one: 'Progresso do dia: $done de 1 hábito feito',
    );
    return '$_temp0';
  }

  @override
  String get todayProgressHeadlineNotStarted => 'Um novo dia para crescer';

  @override
  String get todayProgressHeadlineInProgress => 'Você está quase lá';

  @override
  String get todayProgressHeadlineComplete =>
      'Dia completo! Você ficou 1% melhor hoje.';

  @override
  String todayProgressRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count hábitos para completar o dia.',
      one: 'Falta 1 hábito para completar o dia.',
    );
    return '$_temp0';
  }

  @override
  String get todayProgressCompleteBody =>
      'Cada dia completo faz seu jardim crescer.';

  @override
  String habitCheckInMark(String name) {
    return 'Marcar como feito: $name';
  }

  @override
  String habitCheckInUnmark(String name) {
    return 'Desmarcar: $name';
  }

  @override
  String get habitStreakNone => 'Comece hoje sua sequência';

  @override
  String habitStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias seguidos',
      one: '1 dia seguido',
    );
    return '$_temp0';
  }

  @override
  String habitAtRiskLastChance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sequência em risco: faça hoje para não perder seus $count dias.',
      one: 'Sequência em risco: faça hoje para não perder seu 1 dia.',
    );
    return '$_temp0';
  }

  @override
  String habitAtRiskProtect(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Sequência em risco: você perdeu o último dia. Faça hoje para proteger seus $count dias.',
      one: 'Sequência em risco: você perdeu o último dia. Faça hoje para proteger seu 1 dia.',
    );
    return '$_temp0';
  }

  @override
  String get habitDetailBack => 'Voltar';

  @override
  String get habitDetailEdit => 'Editar';

  @override
  String get habitDetailArchived => 'Arquivado';

  @override
  String habitDetailSubtitleReminder(String schedule, String time) {
    return '$schedule · lembrete às $time';
  }

  @override
  String habitDetailStreakCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String habitDetailStreakRecordLine(int best) {
    String _temp0 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: 'seguidos · recorde: $best dias',
      one: 'seguidos · recorde: 1 dia',
    );
    return '$_temp0';
  }

  @override
  String habitDetailRecord(int best) {
    String _temp0 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: 'Recorde: $best dias',
      one: 'Recorde: 1 dia',
    );
    return '$_temp0';
  }

  @override
  String habitDetailStreakSemantics(String streak, String record) {
    return 'Sequência: $streak. $record.';
  }

  @override
  String habitDetailShieldActive(int level) {
    return 'Escudo nível $level ativo';
  }

  @override
  String get habitDetailShieldInactive => 'Escudo inativo';

  @override
  String habitDetailShieldDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String habitDetailShieldOrdinal(String size) {
    String _temp0 = intl.Intl.selectLogic(size, {
      '2': '2º',
      '3': '3º',
      '4': '4º',
      'other': '$sizeº',
    });
    return '$_temp0';
  }

  @override
  String habitDetailShieldBody(String days, String ordinal) {
    return 'Você pode ficar até $days sem cumprir. No $ordinal dia seguido sem, a chama some e a contagem volta a zero.';
  }

  @override
  String get habitDetailShieldInactiveBody =>
      'Faça seu primeiro check-in para ativar o escudo.';

  @override
  String get habitDetailShieldRange1 => '1–20 dias';

  @override
  String get habitDetailShieldRange2 => '21–65 dias';

  @override
  String get habitDetailShieldRange3 => '66+ dias';

  @override
  String get habitDetailShieldFormed => 'Hábito formado';

  @override
  String habitDetailShieldResets(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: 'zera com $misses faltas',
      one: 'zera com 1 falta',
    );
    return '$_temp0';
  }

  @override
  String get habitDetailShieldCurrent => 'nível atual';

  @override
  String habitDetailStatPercent(int percent) {
    return '$percent%';
  }

  @override
  String get habitDetailStatEmpty => '—';

  @override
  String get habitDetailStatRateLabel => 'conclusão';

  @override
  String habitDetailStatDoneLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vezes feito',
      one: 'vez feito',
      zero: 'vezes feito',
    );
    return '$_temp0';
  }

  @override
  String habitDetailStatDaysLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias desde o início',
      one: 'dia desde o início',
    );
    return '$_temp0';
  }

  @override
  String get habitDetailGridTitle => 'Últimas 6 semanas';

  @override
  String get habitDetailLegendDone => 'Cumprido';

  @override
  String get habitDetailLegendMissed => 'Não cumprido';

  @override
  String get habitDetailLegendNotScheduled => 'Não programado';

  @override
  String habitDetailCellState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'done': 'cumprido',
      'missed': 'não cumprido',
      'pending': 'pendente',
      'notScheduled': 'não programado',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateLong(String weekday, int day, String month) {
    return '$weekday, $day de $month';
  }

  @override
  String habitDetailCellLabel(String date, String state) {
    return '$date: $state';
  }

  @override
  String get habitDetailCellMarkHint => 'Toque para marcar';

  @override
  String get habitDetailCellUnmarkHint => 'Toque para desmarcar';

  @override
  String get habitDetailChartTitle => 'Dias cumpridos por semana';

  @override
  String get habitDetailWeekDateFormat => 'dd/MM';

  @override
  String habitDetailBarSemantics(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Semana de $date: $count dias cumpridos',
      one: 'Semana de $date: 1 dia cumprido',
      zero: 'Semana de $date: 0 dias cumpridos',
    );
    return '$_temp0';
  }

  @override
  String habitDetailBarBeforeStart(String date) {
    return 'Semana de $date: antes do início';
  }

  @override
  String get agendaSubtitle => 'Seu jardim de hábitos';

  @override
  String get agendaPreviousMonth => 'Mês anterior';

  @override
  String get agendaNextMonth => 'Próximo mês';

  @override
  String agendaLevelLegend(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'soil': 'Terra',
      'sprout': 'Broto',
      'leaves': 'Folhas',
      'flower': 'Flor',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String agendaLevelName(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'soil': 'terra',
      'sprout': 'broto',
      'leaves': 'folhas',
      'flower': 'flor',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String agendaDayMonth(int day, String month) {
    return '$day de $month';
  }

  @override
  String agendaToday(String date) {
    return 'Hoje, $date';
  }

  @override
  String agendaCellProgress(String date, int done, int total, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$date: $done de $total hábitos, $level',
      one: '$date: $done de 1 hábito, $level',
    );
    return '$_temp0';
  }

  @override
  String agendaCellNoHabits(String date) {
    return '$date: nenhum hábito programado';
  }

  @override
  String agendaCellScheduled(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date: $count hábitos programados',
      one: '$date: 1 hábito programado',
    );
    return '$_temp0';
  }

  @override
  String agendaDayCount(int done, int total) {
    return '$done de $total';
  }

  @override
  String agendaDayScheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count programados',
      one: '1 programado',
    );
    return '$_temp0';
  }

  @override
  String get agendaTapCircleHint => 'Toque no círculo para marcar';

  @override
  String get agendaSelectDayHint => 'Toque em um dia para ver seus hábitos.';

  @override
  String get agendaNoHabitsOnDay => 'Nenhum hábito programado neste dia.';

  @override
  String agendaRowStateLabel(String name, String state) {
    return '$name: $state';
  }

  @override
  String agendaFloweredDays(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias floridos em $month',
      one: '1 dia florido em $month',
      zero: 'Nenhum dia florido em $month ainda',
    );
    return '$_temp0';
  }

  @override
  String get metricsSubtitle => 'Seu progresso';

  @override
  String get metricsPeriodSelectorLabel => 'Período';

  @override
  String metricsPeriodTab(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Semana',
      'month': 'Mês',
      'year': 'Ano',
      'other': 'Semana',
    });
    return '$_temp0';
  }

  @override
  String metricsPeriodName(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'semana',
      'month': 'mês',
      'year': 'ano',
      'other': 'semana',
    });
    return '$_temp0';
  }

  @override
  String monthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'Jan',
      'm2': 'Fev',
      'm3': 'Mar',
      'm4': 'Abr',
      'm5': 'Mai',
      'm6': 'Jun',
      'm7': 'Jul',
      'm8': 'Ago',
      'm9': 'Set',
      'm10': 'Out',
      'm11': 'Nov',
      'm12': 'Dez',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get metricsAverageLabel => 'média geral';

  @override
  String metricsAverageSemantics(String value) {
    return 'Média geral: $value';
  }

  @override
  String metricsTrendUp(int points) {
    return '+$points';
  }

  @override
  String metricsTrendDown(int points) {
    return '−$points';
  }

  @override
  String get metricsTrendFlat => '0';

  @override
  String metricsTrendLabel(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'pts vs. semana passada',
      'month': 'pts vs. mês anterior',
      'year': 'pts vs. ano anterior',
      'other': 'pts vs. semana passada',
    });
    return '$_temp0';
  }

  @override
  String metricsTrendChange(String direction, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'mais $points pontos',
      one: 'mais 1 ponto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'menos $points pontos',
      one: 'menos 1 ponto',
    );
    String _temp2 = intl.Intl.selectLogic(direction, {
      'up': '$_temp0',
      'down': '$_temp1',
      'other': 'sem variação',
    });
    return '$_temp2';
  }

  @override
  String metricsTrendComparedTo(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'em relação à semana passada',
      'month': 'em relação ao mês anterior',
      'year': 'em relação ao ano anterior',
      'other': 'em relação à semana passada',
    });
    return '$_temp0';
  }

  @override
  String metricsTrendSemantics(String change, String comparedTo) {
    return 'Variação: $change $comparedTo';
  }

  @override
  String get metricsTrendSemanticsEmpty => 'Variação: sem dados';

  @override
  String metricsCheckInsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'check-ins',
      one: 'check-in',
      zero: 'check-ins',
    );
    return '$_temp0';
  }

  @override
  String metricsCheckInsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
      zero: '0 check-ins',
    );
    return '$_temp0';
  }

  @override
  String get metricsChartTitle => 'Desempenho geral';

  @override
  String get metricsChartCaption => '% de hábitos cumpridos';

  @override
  String metricsChartPoint(String label, int percent) {
    return '$label $percent%';
  }

  @override
  String metricsChartPointEmpty(String label) {
    return '$label sem dados';
  }

  @override
  String metricsChartSemantics(String period, String points) {
    return 'Desempenho geral, $period: $points';
  }

  @override
  String get metricsChartEmpty =>
      'Seus dados aparecem aqui depois do primeiro dia.';

  @override
  String get metricsByHabitTitle => 'Por hábito';

  @override
  String get metricsNoActiveHabits => 'Nenhum hábito ativo.';

  @override
  String metricsHabitRate(int percent) {
    return '$percent% de conclusão';
  }

  @override
  String get metricsHabitRateEmpty => 'sem dados de conclusão';

  @override
  String metricsHabitStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sequência de $count dias',
      one: 'sequência de 1 dia',
      zero: 'sem sequência',
    );
    return '$_temp0';
  }

  @override
  String metricsHabitRowLabel(String name, String rate, String streak) {
    return '$name: $rate, $streak. Abrir detalhes.';
  }

  @override
  String get metricsInsightTitle => 'Ponto de atenção';

  @override
  String metricsInsightWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'às segundas',
      'tue': 'às terças',
      'wed': 'às quartas',
      'thu': 'às quintas',
      'fri': 'às sextas',
      'sat': 'aos sábados',
      'sun': 'aos domingos',
      'other': 'nesse dia',
    });
    return '$_temp0';
  }

  @override
  String metricsInsightBody(String name, String onWeekday) {
    return '“$name” é o hábito que mais escapa $onWeekday.';
  }

  @override
  String get metricsInsightSuggestion =>
      'Que tal planejar esse dia com mais carinho?';

  @override
  String get metricsInsightSuggestionReminder =>
      'Que tal um lembrete nesse dia?';

  @override
  String get reminderNotificationBody => 'Hora de cuidar do seu hábito.';

  @override
  String get reminderNotificationBodyAtRisk =>
      'Sua sequência está em risco. Um check-in hoje salva ela.';

  @override
  String get reminderNotificationMarkDone => 'Marcar como feito';

  @override
  String get reminderChannelName => 'Lembretes de hábitos';

  @override
  String get reminderChannelDescription =>
      'Avisos no horário que você escolheu para cada hábito.';

  @override
  String get todaySettingsButton => 'Configurações';

  @override
  String get backupTitle => 'Backup e dados';

  @override
  String get backupAutoTitle => 'Backup automático';

  @override
  String get backupAutoBody =>
      'O Android pode guardar uma cópia do Habloom na sua conta Google e restaurá-la quando você trocar de celular. Isso é controlado nas configurações do sistema.';

  @override
  String get backupManualTitle => 'Backup manual';

  @override
  String get backupManualBody =>
      'Salve todos os seus hábitos e check-ins em um arquivo. Use-o para restaurar seus dados em outro celular.';

  @override
  String backupLastExport(String date) {
    return 'Último backup: $date';
  }

  @override
  String get backupNeverExported => 'Você ainda não exportou seus dados.';

  @override
  String get backupExportButton => 'Exportar dados';

  @override
  String get backupImportButton => 'Importar dados';

  @override
  String get backupExporting => 'Exportando dados';

  @override
  String get backupImporting => 'Importando dados';

  @override
  String backupHabitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos',
      one: '1 hábito',
      zero: '0 hábitos',
    );
    return '$_temp0';
  }

  @override
  String backupCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
      zero: '0 check-ins',
    );
    return '$_temp0';
  }

  @override
  String get backupImportConfirmTitle => 'Importar backup?';

  @override
  String backupImportConfirmBody(String date, String habits, String checkIns) {
    return 'Backup de $date com $habits e $checkIns. Os dados serão mesclados com os deste celular; o que for mais recente prevalece.';
  }

  @override
  String get backupImportConfirmAction => 'Importar';

  @override
  String get backupExportSuccess => 'Backup exportado.';

  @override
  String get backupExportError => 'Não foi possível exportar. Tente de novo.';

  @override
  String backupImportSuccess(String habits, String checkIns) {
    return 'Backup importado: $habits e $checkIns atualizados.';
  }

  @override
  String get backupImportUpToDate => 'Seus dados já estavam atualizados.';

  @override
  String get backupImportErrorNotBackup =>
      'Esse arquivo não é um backup do Habloom.';

  @override
  String get backupImportErrorNewerVersion =>
      'Esse backup foi feito por uma versão mais nova do Habloom. Atualize o app e tente de novo.';

  @override
  String get backupImportErrorCorrupt =>
      'Não foi possível ler esse backup. O arquivo pode estar corrompido.';

  @override
  String get backupImportErrorFailed =>
      'Não foi possível importar. Tente de novo.';

  @override
  String get onboardingSkip => 'Pular';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get onboardingWelcomeTitle => '1% melhor a cada dia';

  @override
  String get onboardingWelcomeBody =>
      'Pequenas ações, repetidas todos os dias, viram grandes mudanças. O Habloom ajuda você a cuidar delas.';

  @override
  String get onboardingWelcomeStart => 'Começar';

  @override
  String get onboardingStreakTitle => 'Sua sequência cresce com você';

  @override
  String get onboardingStreakBody =>
      'Cada dia cumprido aumenta sua sequência. Um dia ruim não apaga tudo: o escudo segura até 1 falta no começo, e fica mais forte com 21 e 66 dias seguidos.';

  @override
  String get onboardingStreakContinue => 'Continuar';

  @override
  String get onboardingFirstHabitTitle => 'Seu primeiro hábito';

  @override
  String get onboardingFirstHabitSkip => 'Pular por agora';

  @override
  String get onboardingNotificationsTitle => 'Quer um lembrete?';

  @override
  String get onboardingNotificationsBody =>
      'Avisamos no horário que você escolher, só nos dias do hábito. Você pode mudar isso quando quiser.';

  @override
  String get onboardingNotificationsAllow => 'Permitir notificações';

  @override
  String get onboardingNotificationsLater => 'Agora não';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsBackupRow => 'Backup e dados';

  @override
  String get settingsBackupSubtitle => 'Exportar e importar seus hábitos';

  @override
  String get settingsAboutRow => 'Sobre o Habloom';

  @override
  String get aboutTitle => 'Sobre o Habloom';

  @override
  String get aboutTagline => '1% melhor a cada dia';

  @override
  String aboutVersion(String name, int code) {
    return 'Versão $name ($code)';
  }

  @override
  String get aboutPrivacyPolicy => 'Política de privacidade';

  @override
  String get aboutPrivacyPolicyHint => 'Abre no navegador';

  @override
  String get aboutLicenses => 'Licenças de código aberto';

  @override
  String get aboutLinkError => 'Não foi possível abrir o link.';
}
