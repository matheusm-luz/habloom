import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// App name shown by the OS task switcher.
  ///
  /// In pt, this message translates to:
  /// **'Habloom'**
  String get appTitle;

  /// Bottom navigation label and title of the Today tab.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get navToday;

  /// Bottom navigation label and title of the Agenda tab.
  ///
  /// In pt, this message translates to:
  /// **'Agenda'**
  String get navAgenda;

  /// Bottom navigation label and title of the Metrics tab.
  ///
  /// In pt, this message translates to:
  /// **'Métricas'**
  String get navMetrics;

  /// Body text of a tab whose feature is not built yet.
  ///
  /// In pt, this message translates to:
  /// **'Em breve por aqui.'**
  String get placeholderComingSoon;

  /// Today header greeting, 05:00 to 11:59.
  ///
  /// In pt, this message translates to:
  /// **'Bom dia'**
  String get todayGreetingMorning;

  /// Today header greeting, 12:00 to 17:59.
  ///
  /// In pt, this message translates to:
  /// **'Boa tarde'**
  String get todayGreetingAfternoon;

  /// Today header greeting, 18:00 to 04:59.
  ///
  /// In pt, this message translates to:
  /// **'Boa noite'**
  String get todayGreetingEvening;

  /// Long date in the Today header, e.g. 'Quinta, 15 de outubro'.
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, {day} de {month}'**
  String todayHeaderDate(String weekday, int day, String month);

  /// Full weekday name, used in the Today date and as the accessible name of the weekday buttons.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, mon{Segunda} tue{Terça} wed{Quarta} thu{Quinta} fri{Sexta} sat{Sábado} sun{Domingo} other{Dia}}'**
  String weekdayLong(String day);

  /// Short weekday name for schedule summaries, e.g. 'Seg, Qua, Sex'.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, mon{Seg} tue{Ter} wed{Qua} thu{Qui} fri{Sex} sat{Sáb} sun{Dom} other{Dia}}'**
  String weekdayShort(String day);

  /// One-letter weekday on the round weekday buttons (S T Q Q S S D).
  ///
  /// In pt, this message translates to:
  /// **'{day, select, mon{S} tue{T} wed{Q} thu{Q} fri{S} sat{S} sun{D} other{?}}'**
  String weekdayLetter(String day);

  /// Title of the list of habits scheduled today.
  ///
  /// In pt, this message translates to:
  /// **'Seus hábitos'**
  String get todayHabitsTitle;

  /// Header of the collapsible section with active habits not scheduled today.
  ///
  /// In pt, this message translates to:
  /// **'Outros dias ({count})'**
  String todayOtherDays(int count);

  /// Header of the collapsible section with archived habits.
  ///
  /// In pt, this message translates to:
  /// **'Arquivados ({count})'**
  String todayArchived(int count);

  /// Footer line at the end of Today.
  ///
  /// In pt, this message translates to:
  /// **'1% melhor por dia = 37× melhor em um ano.'**
  String get todayFooter;

  /// Screen reader label of the + button on Today.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar novo hábito'**
  String get todayAddHabit;

  /// Today empty state title when there is no active habit.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum hábito ainda'**
  String get todayEmptyTitle;

  /// Today empty state body when there is no active habit.
  ///
  /// In pt, this message translates to:
  /// **'Comece pequeno: crie seu primeiro hábito e veja ele crescer.'**
  String get todayEmptyBody;

  /// Today empty state title when no habit is scheduled today.
  ///
  /// In pt, this message translates to:
  /// **'Dia livre'**
  String get todayFreeDayTitle;

  /// Today empty state body when no habit is scheduled today.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum hábito programado para hoje.'**
  String get todayFreeDayBody;

  /// Screen reader action that moves a habit card up on Today.
  ///
  /// In pt, this message translates to:
  /// **'Mover para cima'**
  String get habitMoveUp;

  /// Screen reader action that moves a habit card down on Today.
  ///
  /// In pt, this message translates to:
  /// **'Mover para baixo'**
  String get habitMoveDown;

  /// Frequency option and schedule summary for a daily habit.
  ///
  /// In pt, this message translates to:
  /// **'Todos os dias'**
  String get scheduleEveryDay;

  /// Frequency option for a habit on some weekdays.
  ///
  /// In pt, this message translates to:
  /// **'Dias específicos'**
  String get scheduleSpecificDays;

  /// Title of the New habit form.
  ///
  /// In pt, this message translates to:
  /// **'Novo hábito'**
  String get habitFormNewTitle;

  /// Title of the Edit habit form.
  ///
  /// In pt, this message translates to:
  /// **'Editar hábito'**
  String get habitFormEditTitle;

  /// Screen reader label of the close button of the habit form.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get habitFormClose;

  /// Label of the habit name field.
  ///
  /// In pt, this message translates to:
  /// **'Qual hábito você quer construir?'**
  String get habitFormNameLabel;

  /// Hint inside the empty habit name field.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Caminhar 15 minutos'**
  String get habitFormNameHint;

  /// Helper text below the habit name field.
  ///
  /// In pt, this message translates to:
  /// **'Dica: comece pequeno. Um passo fácil todo dia vale mais que um grande de vez em quando.'**
  String get habitFormNameHelper;

  /// Error when the habit name is blank.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome ao seu hábito.'**
  String get habitFormNameError;

  /// Character counter of the habit name field, shown from 50 characters.
  ///
  /// In pt, this message translates to:
  /// **'{length}/{max}'**
  String habitFormNameCounter(int length, int max);

  /// Label of the icon picker.
  ///
  /// In pt, this message translates to:
  /// **'Ícone'**
  String get habitFormIconLabel;

  /// Label of the frequency picker.
  ///
  /// In pt, this message translates to:
  /// **'Frequência'**
  String get habitFormFrequencyLabel;

  /// Error when 'Dias específicos' has no weekday selected.
  ///
  /// In pt, this message translates to:
  /// **'Escolha pelo menos um dia.'**
  String get habitFormWeekdaysError;

  /// Label of the reminder row in the habit form.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete'**
  String get habitFormReminderLabel;

  /// Accessible name of the reminder switch.
  ///
  /// In pt, this message translates to:
  /// **'Ativar lembrete'**
  String get habitFormReminderSwitch;

  /// Reminder row helper while the switch is off.
  ///
  /// In pt, this message translates to:
  /// **'Sem lembrete'**
  String get habitFormReminderOff;

  /// Reminder row helper while the switch is on.
  ///
  /// In pt, this message translates to:
  /// **'Nos dias programados do hábito.'**
  String get habitFormReminderHelper;

  /// Accessible name of the reminder time field.
  ///
  /// In pt, this message translates to:
  /// **'Horário do lembrete, {time}'**
  String habitFormReminderTime(String time);

  /// Hint under the reminder row when notifications are not allowed.
  ///
  /// In pt, this message translates to:
  /// **'As notificações estão desativadas. Sem elas, o lembrete não aparece.'**
  String get habitFormReminderPermissionHint;

  /// Hint action that asks for the notification permission again.
  ///
  /// In pt, this message translates to:
  /// **'Permitir'**
  String get habitFormReminderPermissionAllow;

  /// Hint action that opens the app's notification settings.
  ///
  /// In pt, this message translates to:
  /// **'Abrir configurações'**
  String get habitFormReminderPermissionSettings;

  /// Info card at the end of the habit form.
  ///
  /// In pt, this message translates to:
  /// **'Sua sequência começa no primeiro check-in. Com 21 dias seguidos você ganha um escudo extra contra dias ruins.'**
  String get habitFormStreakInfo;

  /// Primary button of the New habit form and of the Today empty state.
  ///
  /// In pt, this message translates to:
  /// **'Criar hábito'**
  String get habitFormCreate;

  /// Primary button of the Edit habit form.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get habitFormSave;

  /// Edit habit action that archives the habit.
  ///
  /// In pt, this message translates to:
  /// **'Arquivar hábito'**
  String get habitFormArchive;

  /// Edit habit action that restores an archived habit.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar hábito'**
  String get habitFormRestore;

  /// Destructive Edit habit action that deletes the habit.
  ///
  /// In pt, this message translates to:
  /// **'Excluir hábito'**
  String get habitFormDelete;

  /// Title of the delete confirmation dialog.
  ///
  /// In pt, this message translates to:
  /// **'Excluir hábito?'**
  String get habitDeleteTitle;

  /// Body of the delete confirmation dialog.
  ///
  /// In pt, this message translates to:
  /// **'Esse hábito e todo o histórico dele vão sumir do app. Essa ação não pode ser desfeita.'**
  String get habitDeleteBody;

  /// Confirm button of the delete dialog.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get habitDeleteConfirm;

  /// Generic cancel button of dialogs.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// Title of the dialog shown when closing the habit form with unsaved changes.
  ///
  /// In pt, this message translates to:
  /// **'Descartar alterações?'**
  String get habitDiscardTitle;

  /// Confirm button of the discard dialog.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get habitDiscardConfirm;

  /// Snackbar shown on Today after archiving a habit.
  ///
  /// In pt, this message translates to:
  /// **'Hábito arquivado'**
  String get habitArchivedSnackbar;

  /// Generic undo action of snackbars.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get commonUndo;

  /// Accessible name of a habit icon in the picker. Keys are HabitIcon.key values.
  ///
  /// In pt, this message translates to:
  /// **'{icon, select, walk{Caminhada} water{Água} workout{Treino} cycling{Ciclismo} food{Alimentação} health{Saúde} meditation{Meditação} mind{Mente} sleep{Sono} wakeUp{Acordar cedo} journal{Diário} medication{Remédio} reading{Leitura} study{Estudo} languages{Idiomas} coding{Programação} music{Música} art{Arte} savings{Poupar} finances{Finanças} cleaning{Limpeza} plants{Plantas} home{Casa} wellbeing{Bem-estar} other{Ícone}}'**
  String habitIconLabel(String icon);

  /// Hint next to the "Seus hábitos" title on Today.
  ///
  /// In pt, this message translates to:
  /// **'Toque no círculo para marcar'**
  String get todayCheckHint;

  /// Number in the center of the daily progress ring.
  ///
  /// In pt, this message translates to:
  /// **'{done}/{total}'**
  String todayProgressValue(int done, int total);

  /// Screen reader label of the daily progress card. Plural on total; uses =1, never one (pt 'one' also covers 0).
  ///
  /// In pt, this message translates to:
  /// **'{total, plural, =1{Progresso do dia: {done} de 1 hábito feito} other{Progresso do dia: {done} de {total} hábitos feitos}}'**
  String todayProgressSemantics(int done, int total);

  /// Daily progress card headline when no habit is checked yet.
  ///
  /// In pt, this message translates to:
  /// **'Um novo dia para crescer'**
  String get todayProgressHeadlineNotStarted;

  /// Daily progress card headline when some habits are checked.
  ///
  /// In pt, this message translates to:
  /// **'Você está quase lá'**
  String get todayProgressHeadlineInProgress;

  /// Daily progress card headline when every habit is checked.
  ///
  /// In pt, this message translates to:
  /// **'Dia completo! Você ficou 1% melhor hoje.'**
  String get todayProgressHeadlineComplete;

  /// Daily progress card subline while the day is not complete. Uses =1, never one.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 hábito para completar o dia.} other{Faltam {count} hábitos para completar o dia.}}'**
  String todayProgressRemaining(int count);

  /// Daily progress card subline when the day is complete.
  ///
  /// In pt, this message translates to:
  /// **'Cada dia completo faz seu jardim crescer.'**
  String get todayProgressCompleteBody;

  /// Screen reader label of an unchecked check circle.
  ///
  /// In pt, this message translates to:
  /// **'Marcar como feito: {name}'**
  String habitCheckInMark(String name);

  /// Screen reader label of a checked check circle.
  ///
  /// In pt, this message translates to:
  /// **'Desmarcar: {name}'**
  String habitCheckInUnmark(String name);

  /// Streak label on a habit card when the streak is 0.
  ///
  /// In pt, this message translates to:
  /// **'Comece hoje sua sequência'**
  String get habitStreakNone;

  /// Streak label on a habit card, next to the flame. Uses =1, never one (pt 'one' also covers 0).
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia seguido} other{{count} dias seguidos}}'**
  String habitStreakDays(int count);

  /// At-risk notice on a habit card when one more miss resets the streak. Uses =1, never one.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Sequência em risco: faça hoje para não perder seu 1 dia.} other{Sequência em risco: faça hoje para não perder seus {count} dias.}}'**
  String habitAtRiskLastChance(int count);

  /// At-risk notice on a habit card when more than one miss is still tolerated. Uses =1, never one.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Sequência em risco: você perdeu o último dia. Faça hoje para proteger seu 1 dia.} other{Sequência em risco: você perdeu o último dia. Faça hoje para proteger seus {count} dias.}}'**
  String habitAtRiskProtect(int count);

  /// Screen reader label of the back button on Habit detail.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get habitDetailBack;

  /// Button on Habit detail that opens Edit habit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get habitDetailEdit;

  /// Shown under the habit name on Habit detail when the habit is archived.
  ///
  /// In pt, this message translates to:
  /// **'Arquivado'**
  String get habitDetailArchived;

  /// Habit detail subtitle when the habit has a reminder.
  ///
  /// In pt, this message translates to:
  /// **'{schedule} · lembrete às {time}'**
  String habitDetailSubtitleReminder(String schedule, String time);

  /// Big streak number on the Habit detail streak card. Uses =1, never one (pt 'one' also covers 0).
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String habitDetailStreakCount(int count);

  /// Line under the streak number on the Habit detail streak card. Uses =1, never one (pt 'one' also covers 0).
  ///
  /// In pt, this message translates to:
  /// **'{best, plural, =1{seguidos · recorde: 1 dia} other{seguidos · recorde: {best} dias}}'**
  String habitDetailStreakRecordLine(int best);

  /// Best streak on the Habit detail streak card when the streak is 0, and in its screen reader label. Uses =1, never one (pt 'one' also covers 0).
  ///
  /// In pt, this message translates to:
  /// **'{best, plural, =1{Recorde: 1 dia} other{Recorde: {best} dias}}'**
  String habitDetailRecord(int best);

  /// Screen reader label of the Habit detail streak card, e.g. 'Sequência: 35 dias seguidos. Recorde: 41 dias.'.
  ///
  /// In pt, this message translates to:
  /// **'Sequência: {streak}. {record}.'**
  String habitDetailStreakSemantics(String streak, String record);

  /// Shield card title while the streak is 1 or more.
  ///
  /// In pt, this message translates to:
  /// **'Escudo nível {level} ativo'**
  String habitDetailShieldActive(int level);

  /// Shield card title when the streak is 0.
  ///
  /// In pt, this message translates to:
  /// **'Escudo inativo'**
  String get habitDetailShieldInactive;

  /// Bold part of the shield card body: how many consecutive misses are tolerated. Uses =1, never one (pt 'one' also covers 0).
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String habitDetailShieldDays(int count);

  /// Ordinal of the miss that resets the streak, in the shield card body.
  ///
  /// In pt, this message translates to:
  /// **'{size, select, 2{2º} 3{3º} 4{4º} other{{size}º}}'**
  String habitDetailShieldOrdinal(String size);

  /// Shield card body while the shield is active.
  ///
  /// In pt, this message translates to:
  /// **'Você pode ficar até {days} sem cumprir. No {ordinal} dia seguido sem, a chama some e a contagem volta a zero.'**
  String habitDetailShieldBody(String days, String ordinal);

  /// Shield card body when the streak is 0.
  ///
  /// In pt, this message translates to:
  /// **'Faça seu primeiro check-in para ativar o escudo.'**
  String get habitDetailShieldInactiveBody;

  /// Shield level 1 tile: streak range.
  ///
  /// In pt, this message translates to:
  /// **'1–20 dias'**
  String get habitDetailShieldRange1;

  /// Shield level 2 tile: streak range.
  ///
  /// In pt, this message translates to:
  /// **'21–65 dias'**
  String get habitDetailShieldRange2;

  /// Shield level 3 tile: streak range.
  ///
  /// In pt, this message translates to:
  /// **'66+ dias'**
  String get habitDetailShieldRange3;

  /// Shield level 3 tile: extra line.
  ///
  /// In pt, this message translates to:
  /// **'Hábito formado'**
  String get habitDetailShieldFormed;

  /// Shield level tile: on which miss the streak resets. Uses =1, never one (pt 'one' also covers 0).
  ///
  /// In pt, this message translates to:
  /// **'{misses, plural, =1{zera com 1 falta} other{zera com {misses} faltas}}'**
  String habitDetailShieldResets(int misses);

  /// Screen reader suffix of the highlighted shield level tile.
  ///
  /// In pt, this message translates to:
  /// **'nível atual'**
  String get habitDetailShieldCurrent;

  /// Completion rate tile value.
  ///
  /// In pt, this message translates to:
  /// **'{percent}%'**
  String habitDetailStatPercent(int percent);

  /// Completion rate tile value when no day is counted yet.
  ///
  /// In pt, this message translates to:
  /// **'—'**
  String get habitDetailStatEmpty;

  /// Completion rate tile label.
  ///
  /// In pt, this message translates to:
  /// **'conclusão'**
  String get habitDetailStatRateLabel;

  /// Times done tile label, under the number. Uses =1, never one. Has =0 too: gen-l10n turns =1 into Intl's `one`, which in pt also matches 0.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{vezes feito} =1{vez feito} other{vezes feito}}'**
  String habitDetailStatDoneLabel(int count);

  /// Days since start tile label, under the number. Uses =1, never one (pt 'one' also covers 0).
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{dia desde o início} other{dias desde o início}}'**
  String habitDetailStatDaysLabel(int count);

  /// Title of the recent weeks grid card.
  ///
  /// In pt, this message translates to:
  /// **'Últimas 6 semanas'**
  String get habitDetailGridTitle;

  /// Grid legend: done day.
  ///
  /// In pt, this message translates to:
  /// **'Cumprido'**
  String get habitDetailLegendDone;

  /// Grid legend: missed day.
  ///
  /// In pt, this message translates to:
  /// **'Não cumprido'**
  String get habitDetailLegendMissed;

  /// Grid legend: not scheduled day.
  ///
  /// In pt, this message translates to:
  /// **'Não programado'**
  String get habitDetailLegendNotScheduled;

  /// State part of a grid cell's screen reader label.
  ///
  /// In pt, this message translates to:
  /// **'{state, select, done{cumprido} missed{não cumprido} pending{pendente} notScheduled{não programado} other{}}'**
  String habitDetailCellState(String state);

  /// Long date, e.g. 'Quarta, 15 de outubro'.
  ///
  /// In pt, this message translates to:
  /// **'{weekday}, {day} de {month}'**
  String dateLong(String weekday, int day, String month);

  /// Screen reader label of a grid cell, e.g. 'Quarta, 15 de outubro: cumprido'.
  ///
  /// In pt, this message translates to:
  /// **'{date}: {state}'**
  String habitDetailCellLabel(String date, String state);

  /// Screen reader hint of an editable grid cell that is not done.
  ///
  /// In pt, this message translates to:
  /// **'Toque para marcar'**
  String get habitDetailCellMarkHint;

  /// Screen reader hint of an editable grid cell that is done.
  ///
  /// In pt, this message translates to:
  /// **'Toque para desmarcar'**
  String get habitDetailCellUnmarkHint;

  /// Title of the weekly chart card.
  ///
  /// In pt, this message translates to:
  /// **'Dias cumpridos por semana'**
  String get habitDetailChartTitle;

  /// intl DateFormat pattern of the week label under each chart bar (the week's Monday). Not shown as is.
  ///
  /// In pt, this message translates to:
  /// **'dd/MM'**
  String get habitDetailWeekDateFormat;

  /// Screen reader label of a chart bar. Uses =1, never one. Has =0 too: gen-l10n turns =1 into Intl's `one`, which in pt also matches 0.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Semana de {date}: 0 dias cumpridos} =1{Semana de {date}: 1 dia cumprido} other{Semana de {date}: {count} dias cumpridos}}'**
  String habitDetailBarSemantics(String date, int count);

  /// Screen reader label of a chart bar for a week before the start date.
  ///
  /// In pt, this message translates to:
  /// **'Semana de {date}: antes do início'**
  String habitDetailBarBeforeStart(String date);

  /// Small muted line above the month title on the Agenda.
  ///
  /// In pt, this message translates to:
  /// **'Seu jardim de hábitos'**
  String get agendaSubtitle;

  /// Tooltip and screen reader label of the previous month button.
  ///
  /// In pt, this message translates to:
  /// **'Mês anterior'**
  String get agendaPreviousMonth;

  /// Tooltip and screen reader label of the next month button.
  ///
  /// In pt, this message translates to:
  /// **'Próximo mês'**
  String get agendaNextMonth;

  /// Legend label of a garden level.
  ///
  /// In pt, this message translates to:
  /// **'{level, select, soil{Terra} sprout{Broto} leaves{Folhas} flower{Flor} other{}}'**
  String agendaLevelLegend(String level);

  /// Garden level inside a sentence (cell screen reader label).
  ///
  /// In pt, this message translates to:
  /// **'{level, select, soil{terra} sprout{broto} leaves{folhas} flower{flor} other{}}'**
  String agendaLevelName(String level);

  /// Day and month, e.g. '15 de outubro'.
  ///
  /// In pt, this message translates to:
  /// **'{day} de {month}'**
  String agendaDayMonth(int day, String month);

  /// Prefix for today's date, e.g. 'Hoje, 15 de outubro'.
  ///
  /// In pt, this message translates to:
  /// **'Hoje, {date}'**
  String agendaToday(String date);

  /// Screen reader label of a past or today garden cell, e.g. 'Quarta, 14 de outubro: 3 de 5 hábitos, folhas'. Uses =1, never one; total is at least 1.
  ///
  /// In pt, this message translates to:
  /// **'{total, plural, =1{{date}: {done} de 1 hábito, {level}} other{{date}: {done} de {total} hábitos, {level}}}'**
  String agendaCellProgress(String date, int done, int total, String level);

  /// Screen reader label of a garden cell with no habit counted.
  ///
  /// In pt, this message translates to:
  /// **'{date}: nenhum hábito programado'**
  String agendaCellNoHabits(String date);

  /// Screen reader label of a future garden cell. Uses =1, never one; count is at least 1.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{{date}: 1 hábito programado} other{{date}: {count} hábitos programados}}'**
  String agendaCellScheduled(String date, int count);

  /// Done count in the day details, e.g. '3 de 5'.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total}'**
  String agendaDayCount(int done, int total);

  /// Scheduled count of a future date in the day details. Uses =1, never one; count is at least 1.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 programado} other{{count} programados}}'**
  String agendaDayScheduled(int count);

  /// Hint under the day details title when a row can be toggled.
  ///
  /// In pt, this message translates to:
  /// **'Toque no círculo para marcar'**
  String get agendaTapCircleHint;

  /// Day details text when no date is selected.
  ///
  /// In pt, this message translates to:
  /// **'Toque em um dia para ver seus hábitos.'**
  String get agendaSelectDayHint;

  /// Day details text for a date with no habit counted.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum hábito programado neste dia.'**
  String get agendaNoHabitsOnDay;

  /// Screen reader label of a read-only day details circle, e.g. 'Ler: cumprido'.
  ///
  /// In pt, this message translates to:
  /// **'{name}: {state}'**
  String agendaRowStateLabel(String name, String state);

  /// Flowered-days banner. Uses =0 and =1, never one (pt one also matches 0).
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum dia florido em {month} ainda} =1{1 dia florido em {month}} other{{count} dias floridos em {month}}}'**
  String agendaFloweredDays(int count, String month);

  /// Small line above the Metrics title.
  ///
  /// In pt, this message translates to:
  /// **'Seu progresso'**
  String get metricsSubtitle;

  /// Screen reader label of the Semana / Mês / Ano tab bar.
  ///
  /// In pt, this message translates to:
  /// **'Período'**
  String get metricsPeriodSelectorLabel;

  /// Period selector tab.
  ///
  /// In pt, this message translates to:
  /// **'{period, select, week{Semana} month{Mês} year{Ano} other{Semana}}'**
  String metricsPeriodTab(String period);

  /// Lower-case period name inside the chart's screen reader summary.
  ///
  /// In pt, this message translates to:
  /// **'{period, select, week{semana} month{mês} year{ano} other{semana}}'**
  String metricsPeriodName(String period);

  /// Short month name under the Ano chart points. Not DateFormat.MMM, which gives 'out.' in pt.
  ///
  /// In pt, this message translates to:
  /// **'{month, select, m1{Jan} m2{Fev} m3{Mar} m4{Abr} m5{Mai} m6{Jun} m7{Jul} m8{Ago} m9{Set} m10{Out} m11{Nov} m12{Dez} other{?}}'**
  String monthShort(String month);

  /// Label of the overall average tile.
  ///
  /// In pt, this message translates to:
  /// **'média geral'**
  String get metricsAverageLabel;

  /// Screen reader label of the overall average tile.
  ///
  /// In pt, this message translates to:
  /// **'Média geral: {value}'**
  String metricsAverageSemantics(String value);

  /// Trend tile value when the rate went up.
  ///
  /// In pt, this message translates to:
  /// **'+{points}'**
  String metricsTrendUp(int points);

  /// Trend tile value when the rate went down (a minus sign, not a hyphen).
  ///
  /// In pt, this message translates to:
  /// **'−{points}'**
  String metricsTrendDown(int points);

  /// Trend tile value when the rate did not change.
  ///
  /// In pt, this message translates to:
  /// **'0'**
  String get metricsTrendFlat;

  /// Label of the trend tile.
  ///
  /// In pt, this message translates to:
  /// **'{period, select, week{pts vs. semana passada} month{pts vs. mês anterior} year{pts vs. ano anterior} other{pts vs. semana passada}}'**
  String metricsTrendLabel(String period);

  /// The change part of the trend tile's screen reader label.
  ///
  /// In pt, this message translates to:
  /// **'{direction, select, up{{points, plural, =1{mais 1 ponto} other{mais {points} pontos}}} down{{points, plural, =1{menos 1 ponto} other{menos {points} pontos}}} other{sem variação}}'**
  String metricsTrendChange(String direction, int points);

  /// The comparison part of the trend tile's screen reader label.
  ///
  /// In pt, this message translates to:
  /// **'{period, select, week{em relação à semana passada} month{em relação ao mês anterior} year{em relação ao ano anterior} other{em relação à semana passada}}'**
  String metricsTrendComparedTo(String period);

  /// Screen reader label of the trend tile.
  ///
  /// In pt, this message translates to:
  /// **'Variação: {change} {comparedTo}'**
  String metricsTrendSemantics(String change, String comparedTo);

  /// Screen reader label of the trend tile when either rate is empty.
  ///
  /// In pt, this message translates to:
  /// **'Variação: sem dados'**
  String get metricsTrendSemanticsEmpty;

  /// Label of the check-ins tile. Uses =0 and =1, never one (pt one also matches 0).
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{check-ins} =1{check-in} other{check-ins}}'**
  String metricsCheckInsLabel(int count);

  /// Screen reader label of the check-ins tile. Uses =0 and =1, never one (pt one also matches 0).
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 check-ins} =1{1 check-in} other{{count} check-ins}}'**
  String metricsCheckInsSemantics(int count);

  /// Title of the line chart card.
  ///
  /// In pt, this message translates to:
  /// **'Desempenho geral'**
  String get metricsChartTitle;

  /// Caption of the line chart card.
  ///
  /// In pt, this message translates to:
  /// **'% de hábitos cumpridos'**
  String get metricsChartCaption;

  /// One point of the chart's screen reader summary, e.g. 'Sex 20%'.
  ///
  /// In pt, this message translates to:
  /// **'{label} {percent}%'**
  String metricsChartPoint(String label, int percent);

  /// A chart point with no counted habit-day in the screen reader summary.
  ///
  /// In pt, this message translates to:
  /// **'{label} sem dados'**
  String metricsChartPointEmpty(String label);

  /// Screen reader summary of the chart.
  ///
  /// In pt, this message translates to:
  /// **'Desempenho geral, {period}: {points}'**
  String metricsChartSemantics(String period, String points);

  /// Chart card text when the period has no counted habit-day.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados aparecem aqui depois do primeiro dia.'**
  String get metricsChartEmpty;

  /// Title of the per-habit card.
  ///
  /// In pt, this message translates to:
  /// **'Por hábito'**
  String get metricsByHabitTitle;

  /// Per-habit card text with only archived habits.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum hábito ativo.'**
  String get metricsNoActiveHabits;

  /// Rate part of a per-habit row's screen reader label.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% de conclusão'**
  String metricsHabitRate(int percent);

  /// Rate part of a per-habit row's screen reader label with no counted day.
  ///
  /// In pt, this message translates to:
  /// **'sem dados de conclusão'**
  String get metricsHabitRateEmpty;

  /// Streak part of a per-habit row's screen reader label. Uses =0 and =1, never one.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{sem sequência} =1{sequência de 1 dia} other{sequência de {count} dias}}'**
  String metricsHabitStreak(int count);

  /// Screen reader label of a per-habit row.
  ///
  /// In pt, this message translates to:
  /// **'{name}: {rate}, {streak}. Abrir detalhes.'**
  String metricsHabitRowLabel(String name, String rate, String streak);

  /// Title of the insight card.
  ///
  /// In pt, this message translates to:
  /// **'Ponto de atenção'**
  String get metricsInsightTitle;

  /// Weekday phrase of the insight body.
  ///
  /// In pt, this message translates to:
  /// **'{day, select, mon{às segundas} tue{às terças} wed{às quartas} thu{às quintas} fri{às sextas} sat{aos sábados} sun{aos domingos} other{nesse dia}}'**
  String metricsInsightWeekday(String day);

  /// Insight card body.
  ///
  /// In pt, this message translates to:
  /// **'“{name}” é o hábito que mais escapa {onWeekday}.'**
  String metricsInsightBody(String name, String onWeekday);

  /// Insight card closing line.
  ///
  /// In pt, this message translates to:
  /// **'Que tal planejar esse dia com mais carinho?'**
  String get metricsInsightSuggestion;

  /// Insight card closing line when the named habit has no reminder.
  ///
  /// In pt, this message translates to:
  /// **'Que tal um lembrete nesse dia?'**
  String get metricsInsightSuggestionReminder;

  /// Reminder notification body.
  ///
  /// In pt, this message translates to:
  /// **'Hora de cuidar do seu hábito.'**
  String get reminderNotificationBody;

  /// Reminder notification body when the habit's streak is at risk on that day.
  ///
  /// In pt, this message translates to:
  /// **'Sua sequência está em risco. Um check-in hoje salva ela.'**
  String get reminderNotificationBodyAtRisk;

  /// Reminder notification action that records the check-in.
  ///
  /// In pt, this message translates to:
  /// **'Marcar como feito'**
  String get reminderNotificationMarkDone;

  /// Notification channel name in the system settings.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes de hábitos'**
  String get reminderChannelName;

  /// Notification channel description in the system settings.
  ///
  /// In pt, this message translates to:
  /// **'Avisos no horário que você escolheu para cada hábito.'**
  String get reminderChannelDescription;

  /// Accessible label and tooltip of the settings icon in the Today header; opens the Settings screen.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get todaySettingsButton;

  /// Backup screen app bar title.
  ///
  /// In pt, this message translates to:
  /// **'Backup e dados'**
  String get backupTitle;

  /// Title of the card explaining Android Auto Backup.
  ///
  /// In pt, this message translates to:
  /// **'Backup automático'**
  String get backupAutoTitle;

  /// Body of the Auto Backup card.
  ///
  /// In pt, this message translates to:
  /// **'O Android pode guardar uma cópia do Habloom na sua conta Google e restaurá-la quando você trocar de celular. Isso é controlado nas configurações do sistema.'**
  String get backupAutoBody;

  /// Title of the card with export and import.
  ///
  /// In pt, this message translates to:
  /// **'Backup manual'**
  String get backupManualTitle;

  /// Body of the manual backup card.
  ///
  /// In pt, this message translates to:
  /// **'Salve todos os seus hábitos e check-ins em um arquivo. Use-o para restaurar seus dados em outro celular.'**
  String get backupManualBody;

  /// Date of the last successful export.
  ///
  /// In pt, this message translates to:
  /// **'Último backup: {date}'**
  String backupLastExport(String date);

  /// Shown instead of the last export date before any export.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não exportou seus dados.'**
  String get backupNeverExported;

  /// Primary button that exports everything to a file.
  ///
  /// In pt, this message translates to:
  /// **'Exportar dados'**
  String get backupExportButton;

  /// Secondary button that imports a backup file.
  ///
  /// In pt, this message translates to:
  /// **'Importar dados'**
  String get backupImportButton;

  /// Accessible label of the export button while exporting.
  ///
  /// In pt, this message translates to:
  /// **'Exportando dados'**
  String get backupExporting;

  /// Accessible label of the import button while importing.
  ///
  /// In pt, this message translates to:
  /// **'Importando dados'**
  String get backupImporting;

  /// Number of habits, used inside backupImportConfirmBody and backupImportSuccess. Uses =0 and =1, never one (pt 'one' also covers 0).
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 hábitos} =1{1 hábito} other{{count} hábitos}}'**
  String backupHabitCount(int count);

  /// Number of check-ins, used inside backupImportConfirmBody and backupImportSuccess. Uses =0 and =1, never one.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 check-ins} =1{1 check-in} other{{count} check-ins}}'**
  String backupCheckInCount(int count);

  /// Import confirmation dialog title.
  ///
  /// In pt, this message translates to:
  /// **'Importar backup?'**
  String get backupImportConfirmTitle;

  /// Import confirmation dialog body.
  ///
  /// In pt, this message translates to:
  /// **'Backup de {date} com {habits} e {checkIns}. Os dados serão mesclados com os deste celular; o que for mais recente prevalece.'**
  String backupImportConfirmBody(String date, String habits, String checkIns);

  /// Import confirmation dialog action.
  ///
  /// In pt, this message translates to:
  /// **'Importar'**
  String get backupImportConfirmAction;

  /// Snackbar after a successful export.
  ///
  /// In pt, this message translates to:
  /// **'Backup exportado.'**
  String get backupExportSuccess;

  /// Snackbar when writing the export file fails.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível exportar. Tente de novo.'**
  String get backupExportError;

  /// Snackbar after an import that changed something.
  ///
  /// In pt, this message translates to:
  /// **'Backup importado: {habits} e {checkIns} atualizados.'**
  String backupImportSuccess(String habits, String checkIns);

  /// Snackbar after an import that changed nothing.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados já estavam atualizados.'**
  String get backupImportUpToDate;

  /// Import error: the file is not JSON or not a Habloom backup.
  ///
  /// In pt, this message translates to:
  /// **'Esse arquivo não é um backup do Habloom.'**
  String get backupImportErrorNotBackup;

  /// Import error: the file's format version is newer than the app supports.
  ///
  /// In pt, this message translates to:
  /// **'Esse backup foi feito por uma versão mais nova do Habloom. Atualize o app e tente de novo.'**
  String get backupImportErrorNewerVersion;

  /// Import error: a Habloom backup with an invalid record.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível ler esse backup. O arquivo pode estar corrompido.'**
  String get backupImportErrorCorrupt;

  /// Import error: the picked file cannot be read, or the merge failed and was rolled back.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível importar. Tente de novo.'**
  String get backupImportErrorFailed;

  /// Onboarding: text button that skips the whole flow (Welcome, Streak and shield).
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get onboardingSkip;

  /// Onboarding: screen-reader label of the step indicator dots.
  ///
  /// In pt, this message translates to:
  /// **'Passo {step} de {total}'**
  String onboardingStepLabel(int step, int total);

  /// Onboarding Welcome step: title.
  ///
  /// In pt, this message translates to:
  /// **'1% melhor a cada dia'**
  String get onboardingWelcomeTitle;

  /// Onboarding Welcome step: body text about the 1% idea.
  ///
  /// In pt, this message translates to:
  /// **'Pequenas ações, repetidas todos os dias, viram grandes mudanças. O Habloom ajuda você a cuidar delas.'**
  String get onboardingWelcomeBody;

  /// Onboarding Welcome step: primary button.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get onboardingWelcomeStart;

  /// Onboarding Streak and shield step: title.
  ///
  /// In pt, this message translates to:
  /// **'Sua sequência cresce com você'**
  String get onboardingStreakTitle;

  /// Onboarding Streak and shield step: body text about the flame and the shield tolerance.
  ///
  /// In pt, this message translates to:
  /// **'Cada dia cumprido aumenta sua sequência. Um dia ruim não apaga tudo: o escudo segura até 1 falta no começo, e fica mais forte com 21 e 66 dias seguidos.'**
  String get onboardingStreakBody;

  /// Onboarding Streak and shield step: primary button.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get onboardingStreakContinue;

  /// Onboarding First habit step: title of the New habit form.
  ///
  /// In pt, this message translates to:
  /// **'Seu primeiro hábito'**
  String get onboardingFirstHabitTitle;

  /// Onboarding First habit step: app bar action that skips creating a habit.
  ///
  /// In pt, this message translates to:
  /// **'Pular por agora'**
  String get onboardingFirstHabitSkip;

  /// Onboarding Notifications step: title.
  ///
  /// In pt, this message translates to:
  /// **'Quer um lembrete?'**
  String get onboardingNotificationsTitle;

  /// Onboarding Notifications step: body text explaining reminders.
  ///
  /// In pt, this message translates to:
  /// **'Avisamos no horário que você escolher, só nos dias do hábito. Você pode mudar isso quando quiser.'**
  String get onboardingNotificationsBody;

  /// Onboarding Notifications step: primary button; shows the system permission dialog.
  ///
  /// In pt, this message translates to:
  /// **'Permitir notificações'**
  String get onboardingNotificationsAllow;

  /// Onboarding Notifications step: secondary button; ends the flow without asking.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get onboardingNotificationsLater;

  /// Settings screen: app bar title.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// Settings screen: row that opens the Backup screen.
  ///
  /// In pt, this message translates to:
  /// **'Backup e dados'**
  String get settingsBackupRow;

  /// Settings screen: subtitle of the Backup row.
  ///
  /// In pt, this message translates to:
  /// **'Exportar e importar seus hábitos'**
  String get settingsBackupSubtitle;

  /// Settings screen: row that opens the About screen.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o Habloom'**
  String get settingsAboutRow;

  /// About screen: app bar title.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o Habloom'**
  String get aboutTitle;

  /// About screen: tagline under the logo.
  ///
  /// In pt, this message translates to:
  /// **'1% melhor a cada dia'**
  String get aboutTagline;

  /// About screen: installed version, e.g. 'Versão 1.0.0 (1)'.
  ///
  /// In pt, this message translates to:
  /// **'Versão {name} ({code})'**
  String aboutVersion(String name, int code);

  /// About screen: row that opens the privacy policy in the browser.
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get aboutPrivacyPolicy;

  /// About screen: accessibility hint of the privacy policy row.
  ///
  /// In pt, this message translates to:
  /// **'Abre no navegador'**
  String get aboutPrivacyPolicyHint;

  /// About screen: row that opens the open-source licenses list.
  ///
  /// In pt, this message translates to:
  /// **'Licenças de código aberto'**
  String get aboutLicenses;

  /// About screen: snack bar shown when no app can open the privacy policy link.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o link.'**
  String get aboutLinkError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
