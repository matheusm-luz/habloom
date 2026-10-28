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
