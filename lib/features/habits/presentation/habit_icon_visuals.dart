import 'package:flutter/material.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/metrics/domain/date_range.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// How a [HabitIcon] is drawn and named.
extension HabitIconVisuals on HabitIcon {
  /// The Lucide stroke icon.
  IconData get iconData => switch (this) {
    HabitIcon.walk => LucideIcons.footprints,
    HabitIcon.water => LucideIcons.droplet,
    HabitIcon.workout => LucideIcons.dumbbell,
    HabitIcon.cycling => LucideIcons.bike,
    HabitIcon.food => LucideIcons.apple,
    HabitIcon.health => LucideIcons.heartPulse,
    HabitIcon.meditation => LucideIcons.leaf,
    HabitIcon.mind => LucideIcons.brain,
    HabitIcon.sleep => LucideIcons.moon,
    HabitIcon.wakeUp => LucideIcons.sunrise,
    HabitIcon.journal => LucideIcons.notebookPen,
    HabitIcon.medication => LucideIcons.pill,
    HabitIcon.reading => LucideIcons.bookOpen,
    HabitIcon.study => LucideIcons.graduationCap,
    HabitIcon.languages => LucideIcons.languages,
    HabitIcon.coding => LucideIcons.code,
    HabitIcon.music => LucideIcons.music,
    HabitIcon.art => LucideIcons.palette,
    HabitIcon.savings => LucideIcons.piggyBank,
    HabitIcon.finances => LucideIcons.wallet,
    HabitIcon.cleaning => LucideIcons.sprayCan,
    HabitIcon.plants => LucideIcons.sprout,
    HabitIcon.home => LucideIcons.house,
    HabitIcon.wellbeing => LucideIcons.smile,
  };

  /// The accessible name, e.g. "Caminhada".
  String label(AppLocalizations l10n) => l10n.habitIconLabel(key);
}

/// ISO weekday (Monday is 1) to the key the weekday ARB selects use.
String _weekdayKey(int isoWeekday) {
  RangeError.checkValueInInterval(isoWeekday, 1, 7, 'isoWeekday');
  return const ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'][isoWeekday -
      1];
}

/// "Segunda" / "Monday".
String weekdayLongName(AppLocalizations l10n, int isoWeekday) =>
    l10n.weekdayLong(_weekdayKey(isoWeekday));

/// "Seg" / "Mon".
String weekdayShortName(AppLocalizations l10n, int isoWeekday) =>
    l10n.weekdayShort(_weekdayKey(isoWeekday));

/// "S" / "M", for the round weekday buttons.
String weekdayLetter(AppLocalizations l10n, int isoWeekday) =>
    l10n.weekdayLetter(_weekdayKey(isoWeekday));

/// "às sextas" / "on Fridays", for the Metrics insight.
String insightWeekdayPhrase(AppLocalizations l10n, int isoWeekday) =>
    l10n.metricsInsightWeekday(_weekdayKey(isoWeekday));

/// "Todos os dias", or the short weekday names, e.g. "Seg, Qua, Sex".
String scheduleSummary(Schedule schedule, AppLocalizations l10n) =>
    switch (schedule) {
      DailySchedule() => l10n.scheduleEveryDay,
      WeekdaysSchedule() => [
        for (final day in schedule.weekdays) weekdayShortName(l10n, day),
      ].join(', '),
    };

/// [time] in the device's time format: "07:30", or "7:30 AM" on a 12-hour
/// English device.
String formatReminderTime(BuildContext context, LocalTime time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: time.hour, minute: time.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// The schedule summary, with " · lembrete às 07:30" when the habit has a
/// reminder and is not archived (an archived habit gets no reminders).
String habitSubtitle(BuildContext context, Habit habit) {
  final l10n = AppLocalizations.of(context);
  final schedule = scheduleSummary(habit.schedule, l10n);
  final time = habit.reminderTime;
  if (time == null || habit.isArchived) return schedule;
  return l10n.habitDetailSubtitleReminder(
    schedule,
    formatReminderTime(context, time),
  );
}

/// "Quarta, 15 de outubro" / "Wednesday, October 15".
String longDate(AppLocalizations l10n, LocalDate date) => l10n.dateLong(
  weekdayLongName(l10n, date.weekday),
  date.day,
  monthName(l10n, YearMonth.of(date)),
);

/// "15 de outubro" / "October 15".
String dayMonth(AppLocalizations l10n, LocalDate date) =>
    l10n.agendaDayMonth(date.day, monthName(l10n, YearMonth.of(date)));

/// The month's name as used inside a sentence: "outubro" / "October".
String monthName(AppLocalizations l10n, YearMonth month) =>
    DateFormat.MMMM(l10n.localeName).format(DateTime(month.year, month.month));

/// A week's label from its Monday: "13/10" / "10/13".
String weekLabel(AppLocalizations l10n, LocalDate monday) => DateFormat(
  l10n.habitDetailWeekDateFormat,
  l10n.localeName,
).format(DateTime(monday.year, monday.month, monday.day));

/// A month's short name for chart labels: "Mai" / "May".
String monthShortName(AppLocalizations l10n, int month) {
  RangeError.checkValueInInterval(month, 1, 12, 'month');
  return l10n.monthShort('m$month');
}

/// The label under a Metrics chart point: the weekday ("Sex"), the week's
/// Monday ("07/09") or the month ("Out").
String metricsPointLabel(
  AppLocalizations l10n,
  MetricsPeriod period,
  DateRange bucket,
) => switch (period) {
  MetricsPeriod.week => weekdayShortName(l10n, bucket.first.weekday),
  MetricsPeriod.month => weekLabel(l10n, bucket.first),
  MetricsPeriod.year => monthShortName(l10n, bucket.first.month),
};
