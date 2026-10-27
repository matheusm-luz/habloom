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
}
