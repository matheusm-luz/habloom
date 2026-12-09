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
  String get habitFormReminderLabel => 'Reminder';

  @override
  String get habitFormReminderSwitch => 'Turn on reminder';

  @override
  String get habitFormReminderOff => 'No reminder';

  @override
  String get habitFormReminderHelper => 'On the habit\'s scheduled days.';

  @override
  String habitFormReminderTime(String time) {
    return 'Reminder time, $time';
  }

  @override
  String get habitFormReminderPermissionHint =>
      'Notifications are off. Without them, the reminder won\'t show.';

  @override
  String get habitFormReminderPermissionAllow => 'Allow';

  @override
  String get habitFormReminderPermissionSettings => 'Open settings';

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

  @override
  String get habitDetailBack => 'Back';

  @override
  String get habitDetailEdit => 'Edit';

  @override
  String get habitDetailArchived => 'Archived';

  @override
  String habitDetailSubtitleReminder(String schedule, String time) {
    return '$schedule · reminder at $time';
  }

  @override
  String habitDetailStreakCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String habitDetailStreakRecordLine(int best) {
    String _temp0 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: 'in a row · best: $best days',
      one: 'in a row · best: 1 day',
    );
    return '$_temp0';
  }

  @override
  String habitDetailRecord(int best) {
    String _temp0 = intl.Intl.pluralLogic(
      best,
      locale: localeName,
      other: 'Best: $best days',
      one: 'Best: 1 day',
    );
    return '$_temp0';
  }

  @override
  String habitDetailStreakSemantics(String streak, String record) {
    return 'Streak: $streak. $record.';
  }

  @override
  String habitDetailShieldActive(int level) {
    return 'Shield level $level active';
  }

  @override
  String get habitDetailShieldInactive => 'Shield inactive';

  @override
  String habitDetailShieldDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String habitDetailShieldOrdinal(String size) {
    String _temp0 = intl.Intl.selectLogic(size, {
      '2': '2nd',
      '3': '3rd',
      '4': '4th',
      'other': '${size}th',
    });
    return '$_temp0';
  }

  @override
  String habitDetailShieldBody(String days, String ordinal) {
    return 'You can go up to $days without doing it. On the $ordinal missed day in a row, the flame goes out and the count goes back to zero.';
  }

  @override
  String get habitDetailShieldInactiveBody =>
      'Check in for the first time to turn on the shield.';

  @override
  String get habitDetailShieldRange1 => '1–20 days';

  @override
  String get habitDetailShieldRange2 => '21–65 days';

  @override
  String get habitDetailShieldRange3 => '66+ days';

  @override
  String get habitDetailShieldFormed => 'Habit formed';

  @override
  String habitDetailShieldResets(int misses) {
    String _temp0 = intl.Intl.pluralLogic(
      misses,
      locale: localeName,
      other: 'resets after $misses misses',
      one: 'resets after 1 miss',
    );
    return '$_temp0';
  }

  @override
  String get habitDetailShieldCurrent => 'current level';

  @override
  String habitDetailStatPercent(int percent) {
    return '$percent%';
  }

  @override
  String get habitDetailStatEmpty => '—';

  @override
  String get habitDetailStatRateLabel => 'completion';

  @override
  String habitDetailStatDoneLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'times done',
      one: 'time done',
      zero: 'times done',
    );
    return '$_temp0';
  }

  @override
  String habitDetailStatDaysLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days since start',
      one: 'day since start',
    );
    return '$_temp0';
  }

  @override
  String get habitDetailGridTitle => 'Last 6 weeks';

  @override
  String get habitDetailLegendDone => 'Done';

  @override
  String get habitDetailLegendMissed => 'Missed';

  @override
  String get habitDetailLegendNotScheduled => 'Not scheduled';

  @override
  String habitDetailCellState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'done': 'done',
      'missed': 'missed',
      'pending': 'pending',
      'notScheduled': 'not scheduled',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dateLong(String weekday, int day, String month) {
    return '$weekday, $month $day';
  }

  @override
  String habitDetailCellLabel(String date, String state) {
    return '$date: $state';
  }

  @override
  String get habitDetailCellMarkHint => 'Tap to mark';

  @override
  String get habitDetailCellUnmarkHint => 'Tap to unmark';

  @override
  String get habitDetailChartTitle => 'Days done per week';

  @override
  String get habitDetailWeekDateFormat => 'MM/dd';

  @override
  String habitDetailBarSemantics(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Week of $date: $count days done',
      one: 'Week of $date: 1 day done',
      zero: 'Week of $date: 0 days done',
    );
    return '$_temp0';
  }

  @override
  String habitDetailBarBeforeStart(String date) {
    return 'Week of $date: before start';
  }

  @override
  String get agendaSubtitle => 'Your habit garden';

  @override
  String get agendaPreviousMonth => 'Previous month';

  @override
  String get agendaNextMonth => 'Next month';

  @override
  String agendaLevelLegend(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'soil': 'Soil',
      'sprout': 'Sprout',
      'leaves': 'Leaves',
      'flower': 'Flower',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String agendaLevelName(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'soil': 'soil',
      'sprout': 'sprout',
      'leaves': 'leaves',
      'flower': 'flower',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String agendaDayMonth(int day, String month) {
    return '$month $day';
  }

  @override
  String agendaToday(String date) {
    return 'Today, $date';
  }

  @override
  String agendaCellProgress(String date, int done, int total, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$date: $done of $total habits, $level',
      one: '$date: $done of 1 habit, $level',
    );
    return '$_temp0';
  }

  @override
  String agendaCellNoHabits(String date) {
    return '$date: no habits scheduled';
  }

  @override
  String agendaCellScheduled(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date: $count habits scheduled',
      one: '$date: 1 habit scheduled',
    );
    return '$_temp0';
  }

  @override
  String agendaDayCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String agendaDayScheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scheduled',
      one: '1 scheduled',
    );
    return '$_temp0';
  }

  @override
  String get agendaTapCircleHint => 'Tap the circle to mark';

  @override
  String get agendaSelectDayHint => 'Tap a day to see your habits.';

  @override
  String get agendaNoHabitsOnDay => 'No habits scheduled on this day.';

  @override
  String agendaRowStateLabel(String name, String state) {
    return '$name: $state';
  }

  @override
  String agendaFloweredDays(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in bloom in $month',
      one: '1 day in bloom in $month',
      zero: 'No days in bloom in $month yet',
    );
    return '$_temp0';
  }

  @override
  String get metricsSubtitle => 'Your progress';

  @override
  String get metricsPeriodSelectorLabel => 'Period';

  @override
  String metricsPeriodTab(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Week',
      'month': 'Month',
      'year': 'Year',
      'other': 'Week',
    });
    return '$_temp0';
  }

  @override
  String metricsPeriodName(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'week',
      'month': 'month',
      'year': 'year',
      'other': 'week',
    });
    return '$_temp0';
  }

  @override
  String monthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'Jan',
      'm2': 'Feb',
      'm3': 'Mar',
      'm4': 'Apr',
      'm5': 'May',
      'm6': 'Jun',
      'm7': 'Jul',
      'm8': 'Aug',
      'm9': 'Sep',
      'm10': 'Oct',
      'm11': 'Nov',
      'm12': 'Dec',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get metricsAverageLabel => 'overall average';

  @override
  String metricsAverageSemantics(String value) {
    return 'Overall average: $value';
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
      'week': 'pts vs. last week',
      'month': 'pts vs. previous month',
      'year': 'pts vs. previous year',
      'other': 'pts vs. last week',
    });
    return '$_temp0';
  }

  @override
  String metricsTrendChange(String direction, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'up $points points',
      one: 'up 1 point',
    );
    String _temp1 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'down $points points',
      one: 'down 1 point',
    );
    String _temp2 = intl.Intl.selectLogic(direction, {
      'up': '$_temp0',
      'down': '$_temp1',
      'other': 'no change',
    });
    return '$_temp2';
  }

  @override
  String metricsTrendComparedTo(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'compared with last week',
      'month': 'compared with the previous month',
      'year': 'compared with the previous year',
      'other': 'compared with last week',
    });
    return '$_temp0';
  }

  @override
  String metricsTrendSemantics(String change, String comparedTo) {
    return 'Change: $change $comparedTo';
  }

  @override
  String get metricsTrendSemanticsEmpty => 'Change: no data';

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
  String get metricsChartTitle => 'Overall performance';

  @override
  String get metricsChartCaption => '% of habits done';

  @override
  String metricsChartPoint(String label, int percent) {
    return '$label $percent%';
  }

  @override
  String metricsChartPointEmpty(String label) {
    return '$label no data';
  }

  @override
  String metricsChartSemantics(String period, String points) {
    return 'Overall performance, $period: $points';
  }

  @override
  String get metricsChartEmpty =>
      'Your data shows up here after your first day.';

  @override
  String get metricsByHabitTitle => 'By habit';

  @override
  String get metricsNoActiveHabits => 'No active habits.';

  @override
  String metricsHabitRate(int percent) {
    return '$percent% completion';
  }

  @override
  String get metricsHabitRateEmpty => 'no completion data';

  @override
  String metricsHabitStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
      zero: 'no streak',
    );
    return '$_temp0';
  }

  @override
  String metricsHabitRowLabel(String name, String rate, String streak) {
    return '$name: $rate, $streak. Open details.';
  }

  @override
  String get metricsInsightTitle => 'Needs attention';

  @override
  String metricsInsightWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'on Mondays',
      'tue': 'on Tuesdays',
      'wed': 'on Wednesdays',
      'thu': 'on Thursdays',
      'fri': 'on Fridays',
      'sat': 'on Saturdays',
      'sun': 'on Sundays',
      'other': 'on that day',
    });
    return '$_temp0';
  }

  @override
  String metricsInsightBody(String name, String onWeekday) {
    return '“$name” is the habit you miss most $onWeekday.';
  }

  @override
  String get metricsInsightSuggestion =>
      'How about planning that day with extra care?';

  @override
  String get metricsInsightSuggestionReminder =>
      'How about a reminder on that day?';

  @override
  String get reminderNotificationBody => 'Time to tend to your habit.';

  @override
  String get reminderNotificationBodyAtRisk =>
      'Your streak is at risk. A check-in today saves it.';

  @override
  String get reminderNotificationMarkDone => 'Mark as done';

  @override
  String get reminderChannelName => 'Habit reminders';

  @override
  String get reminderChannelDescription =>
      'Alerts at the time you chose for each habit.';

  @override
  String get todaySettingsButton => 'Settings';

  @override
  String get backupTitle => 'Backup and data';

  @override
  String get backupAutoTitle => 'Automatic backup';

  @override
  String get backupAutoBody =>
      'Android can keep a copy of Habloom in your Google account and restore it when you change phones. This is controlled in the system settings.';

  @override
  String get backupManualTitle => 'Manual backup';

  @override
  String get backupManualBody =>
      'Save all your habits and check-ins to a file. Use it to restore your data on another phone.';

  @override
  String backupLastExport(String date) {
    return 'Last backup: $date';
  }

  @override
  String get backupNeverExported => 'You haven\'t exported your data yet.';

  @override
  String get backupExportButton => 'Export data';

  @override
  String get backupImportButton => 'Import data';

  @override
  String get backupExporting => 'Exporting data';

  @override
  String get backupImporting => 'Importing data';

  @override
  String backupHabitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits',
      one: '1 habit',
      zero: '0 habits',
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
  String get backupImportConfirmTitle => 'Import backup?';

  @override
  String backupImportConfirmBody(String date, String habits, String checkIns) {
    return 'Backup from $date with $habits and $checkIns. The data will be merged with this phone\'s; whatever is most recent wins.';
  }

  @override
  String get backupImportConfirmAction => 'Import';

  @override
  String get backupExportSuccess => 'Backup exported.';

  @override
  String get backupExportError => 'Couldn\'t export. Try again.';

  @override
  String backupImportSuccess(String habits, String checkIns) {
    return 'Backup imported: $habits and $checkIns updated.';
  }

  @override
  String get backupImportUpToDate => 'Your data was already up to date.';

  @override
  String get backupImportErrorNotBackup => 'This file isn\'t a Habloom backup.';

  @override
  String get backupImportErrorNewerVersion =>
      'This backup was made by a newer version of Habloom. Update the app and try again.';

  @override
  String get backupImportErrorCorrupt =>
      'Couldn\'t read this backup. The file may be corrupted.';

  @override
  String get backupImportErrorFailed => 'Couldn\'t import. Try again.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingWelcomeTitle => '1% better every day';

  @override
  String get onboardingWelcomeBody =>
      'Small actions, repeated every day, turn into big changes. Habloom helps you look after them.';

  @override
  String get onboardingWelcomeStart => 'Get started';

  @override
  String get onboardingStreakTitle => 'Your streak grows with you';

  @override
  String get onboardingStreakBody =>
      'Every day you complete grows your streak. One bad day doesn\'t erase it all: the shield covers up to 1 miss at first, and gets stronger at 21 and 66 days in a row.';

  @override
  String get onboardingStreakContinue => 'Continue';

  @override
  String get onboardingFirstHabitTitle => 'Your first habit';

  @override
  String get onboardingFirstHabitSkip => 'Skip for now';

  @override
  String get onboardingNotificationsTitle => 'Want a reminder?';

  @override
  String get onboardingNotificationsBody =>
      'We\'ll remind you at the time you choose, only on the habit\'s days. You can change this anytime.';

  @override
  String get onboardingNotificationsAllow => 'Allow notifications';

  @override
  String get onboardingNotificationsLater => 'Not now';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsBackupRow => 'Backup and data';

  @override
  String get settingsBackupSubtitle => 'Export and import your habits';

  @override
  String get settingsAboutRow => 'About Habloom';

  @override
  String get aboutTitle => 'About Habloom';

  @override
  String get aboutTagline => '1% better every day';

  @override
  String aboutVersion(String name, int code) {
    return 'Version $name ($code)';
  }

  @override
  String get aboutPrivacyPolicy => 'Privacy policy';

  @override
  String get aboutPrivacyPolicyHint => 'Opens in the browser';

  @override
  String get aboutLicenses => 'Open-source licenses';

  @override
  String get aboutLinkError => 'Couldn\'t open the link.';
}
