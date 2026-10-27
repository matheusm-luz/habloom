// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Habloom';

  @override
  String get navToday => 'Today';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navMetrics => 'Metrics';

  @override
  String get placeholderComingSoon => 'Coming soon.';

  @override
  String get todayGreetingMorning => 'Good morning';

  @override
  String get todayGreetingAfternoon => 'Good afternoon';

  @override
  String get todayGreetingEvening => 'Good evening';

  @override
  String todayHeaderDate(String weekday, int day, String month) {
    return '$weekday, $month $day';
  }

  @override
  String weekdayLong(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Monday',
      'tue': 'Tuesday',
      'wed': 'Wednesday',
      'thu': 'Thursday',
      'fri': 'Friday',
      'sat': 'Saturday',
      'sun': 'Sunday',
      'other': 'Day',
    });
    return '$_temp0';
  }

  @override
  String weekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Mon',
      'tue': 'Tue',
      'wed': 'Wed',
      'thu': 'Thu',
      'fri': 'Fri',
      'sat': 'Sat',
      'sun': 'Sun',
      'other': 'Day',
    });
    return '$_temp0';
  }

  @override
  String weekdayLetter(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'M',
      'tue': 'T',
      'wed': 'W',
      'thu': 'T',
      'fri': 'F',
      'sat': 'S',
      'sun': 'S',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get todayHabitsTitle => 'Your habits';

  @override
  String todayOtherDays(int count) {
    return 'Other days ($count)';
  }

  @override
  String todayArchived(int count) {
    return 'Archived ($count)';
  }

  @override
  String get todayFooter => '1% better every day = 37× better in a year.';

  @override
  String get todayAddHabit => 'Add new habit';

  @override
  String get todayEmptyTitle => 'No habits yet';

  @override
  String get todayEmptyBody =>
      'Start small: create your first habit and watch it grow.';

  @override
  String get todayFreeDayTitle => 'Free day';

  @override
  String get todayFreeDayBody => 'No habits scheduled for today.';

  @override
  String get habitMoveUp => 'Move up';

  @override
  String get habitMoveDown => 'Move down';

  @override
  String get scheduleEveryDay => 'Every day';

  @override
  String get scheduleSpecificDays => 'Specific days';

  @override
  String get habitFormNewTitle => 'New habit';

  @override
  String get habitFormEditTitle => 'Edit habit';

  @override
  String get habitFormClose => 'Close';

  @override
  String get habitFormNameLabel => 'What habit do you want to build?';

  @override
  String get habitFormNameHint => 'E.g. Walk for 15 minutes';

  @override
  String get habitFormNameHelper =>
      'Tip: start small. An easy step every day beats a big one now and then.';

  @override
  String get habitFormNameError => 'Give your habit a name.';

  @override
  String habitFormNameCounter(int length, int max) {
    return '$length/$max';
  }

  @override
  String get habitFormIconLabel => 'Icon';

  @override
  String get habitFormFrequencyLabel => 'Frequency';

  @override
  String get habitFormWeekdaysError => 'Pick at least one day.';

  @override
  String get habitFormStreakInfo =>
      'Your streak starts with your first check-in. After 21 days in a row you earn an extra shield against bad days.';

  @override
  String get habitFormCreate => 'Create habit';

  @override
  String get habitFormSave => 'Save';

  @override
  String get habitFormArchive => 'Archive habit';

  @override
  String get habitFormRestore => 'Restore habit';

  @override
  String get habitFormDelete => 'Delete habit';

  @override
  String get habitDeleteTitle => 'Delete habit?';

  @override
  String get habitDeleteBody =>
      'This habit and all its history will be removed from the app. This can\'t be undone.';

  @override
  String get habitDeleteConfirm => 'Delete';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get habitDiscardTitle => 'Discard changes?';

  @override
  String get habitDiscardConfirm => 'Discard';

  @override
  String get habitArchivedSnackbar => 'Habit archived';

  @override
  String get commonUndo => 'Undo';

  @override
  String habitIconLabel(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'walk': 'Walking',
      'water': 'Water',
      'workout': 'Workout',
      'cycling': 'Cycling',
      'food': 'Nutrition',
      'health': 'Health',
      'meditation': 'Meditation',
      'mind': 'Mind',
      'sleep': 'Sleep',
      'wakeUp': 'Wake up early',
      'journal': 'Journal',
      'medication': 'Medication',
      'reading': 'Reading',
      'study': 'Study',
      'languages': 'Languages',
      'coding': 'Coding',
      'music': 'Music',
      'art': 'Art',
      'savings': 'Savings',
      'finances': 'Finances',
      'cleaning': 'Cleaning',
      'plants': 'Plants',
      'home': 'Home',
      'wellbeing': 'Well-being',
      'other': 'Icon',
    });
    return '$_temp0';
  }

  @override
  String get todayCheckHint => 'Tap the circle to check off';

  @override
  String todayProgressValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayProgressSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Today\'s progress: $done of $total habits done',
      one: 'Today\'s progress: $done of 1 habit done',
    );
    return '$_temp0';
  }

  @override
  String get todayProgressHeadlineNotStarted => 'A new day to grow';

  @override
  String get todayProgressHeadlineInProgress => 'You\'re almost there';

  @override
  String get todayProgressHeadlineComplete =>
      'Day complete! You got 1% better today.';

  @override
  String todayProgressRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits left to complete the day.',
      one: '1 habit left to complete the day.',
    );
    return '$_temp0';
  }

  @override
  String get todayProgressCompleteBody =>
      'Every complete day makes your garden grow.';

  @override
  String habitCheckInMark(String name) {
    return 'Mark as done: $name';
  }

  @override
  String habitCheckInUnmark(String name) {
    return 'Unmark: $name';
  }

  @override
  String get habitStreakNone => 'Start your streak today';

  @override
  String habitStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String habitAtRiskLastChance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Streak at risk: do it today to keep your $count-day streak.',
      one: 'Streak at risk: do it today to keep your 1-day streak.',
    );
    return '$_temp0';
  }

  @override
  String habitAtRiskProtect(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Streak at risk: you missed the last day. Do it today to protect your $count-day streak.',
      one: 'Streak at risk: you missed the last day. Do it today to protect your 1-day streak.',
    );
    return '$_temp0';
  }
}
