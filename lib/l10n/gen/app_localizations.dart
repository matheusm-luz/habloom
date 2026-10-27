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
