import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/metrics/domain/date_range.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final pt = lookupAppLocalizations(const Locale('pt'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('every icon maps to its own IconData', () {
    final icons = {for (final icon in HabitIcon.values) icon.iconData};
    expect(icons, hasLength(HabitIcon.values.length));
  });

  test('every icon has a real label in pt and en (not the fallback)', () {
    for (final icon in HabitIcon.values) {
      for (final (l10n, fallback) in [(pt, 'Ícone'), (en, 'Icon')]) {
        final label = icon.label(l10n);
        expect(label, isNotEmpty, reason: icon.key);
        expect(
          label,
          isNot(fallback),
          reason: '${icon.key} ${l10n.localeName}',
        );
      }
    }
    expect(HabitIcon.walk.label(pt), 'Caminhada');
    expect(HabitIcon.walk.label(en), 'Walking');
    expect(HabitIcon.wakeUp.label(pt), 'Acordar cedo');
  });

  test('every weekday has a long, short and letter name', () {
    for (var day = 1; day <= 7; day++) {
      for (final l10n in [pt, en]) {
        expect(weekdayLongName(l10n, day), isNot('Dia'));
        expect(weekdayLongName(l10n, day), isNot('Day'));
        expect(weekdayLetter(l10n, day), isNot('?'));
      }
    }
    expect(weekdayLongName(pt, DateTime.monday), 'Segunda');
    expect(weekdayLongName(en, DateTime.sunday), 'Sunday');
    expect(weekdayLetter(pt, DateTime.wednesday), 'Q');
  });

  group('scheduleSummary', () {
    test('daily is "Todos os dias"', () {
      expect(scheduleSummary(const DailySchedule(), pt), 'Todos os dias');
      expect(scheduleSummary(const DailySchedule(), en), 'Every day');
    });

    test('Mon/Wed/Fri lists the short names Monday first', () {
      final schedule = Schedule.fromWeekdays(const {5, 1, 3});
      expect(scheduleSummary(schedule, pt), 'Seg, Qua, Sex');
      expect(scheduleSummary(schedule, en), 'Mon, Wed, Fri');
    });
  });

  group('dates', () {
    setUpAll(initializeDateFormatting);

    test('longDate', () {
      expect(longDate(pt, LocalDate(2026, 10, 14)), 'Quarta, 14 de outubro');
      expect(longDate(en, LocalDate(2026, 10, 14)), 'Wednesday, October 14');
    });

    test('dayMonth', () {
      expect(dayMonth(pt, LocalDate(2026, 10, 15)), '15 de outubro');
      expect(dayMonth(en, LocalDate(2026, 10, 15)), 'October 15');
    });

    test('monthName', () {
      expect(monthName(pt, YearMonth(2026, 10)), 'outubro');
      expect(monthName(en, YearMonth(2026, 10)), 'October');
    });
  });

  group('metrics labels', () {
    setUpAll(initializeDateFormatting);

    test('monthShortName', () {
      expect(monthShortName(pt, 5), 'Mai');
      expect(monthShortName(en, 5), 'May');
      expect(monthShortName(pt, 10), 'Out');
      expect(monthShortName(en, 10), 'Oct');
    });

    test('metricsPointLabel', () {
      final friday = LocalDate(2026, 10, 9);
      final week = DateRange(LocalDate(2026, 9, 7), LocalDate(2026, 9, 13));
      final october = DateRange(
        LocalDate(2026, 10, 1),
        LocalDate(2026, 10, 31),
      );
      for (final (l10n, labels) in [
        (pt, ['Sex', '07/09', 'Out']),
        (en, ['Fri', '09/07', 'Oct']),
      ]) {
        expect([
          metricsPointLabel(
            l10n,
            MetricsPeriod.week,
            DateRange(friday, friday),
          ),
          metricsPointLabel(l10n, MetricsPeriod.month, week),
          metricsPointLabel(l10n, MetricsPeriod.year, october),
        ], labels);
      }
    });
  });

  group('reminder (spec 006)', () {
    const morning = LocalTime(7, 30);
    final created = DateTime.utc(2026, 10, 1, 12);
    Habit mwf({LocalTime? reminder, bool archived = false}) => Habit(
      id: 'h1',
      name: 'Ler',
      icon: HabitIcon.reading,
      schedule: Schedule.fromWeekdays(const {1, 3, 5}),
      startDate: LocalDate(2026, 10, 1),
      sortOrder: 0,
      createdAt: created,
      updatedAt: created,
      archivedAt: archived ? created : null,
      reminderTime: reminder,
    );

    /// A context in [locale], with the device clock in 24 h or 12 h.
    Future<BuildContext> contextIn(
      WidgetTester tester,
      Locale locale, {
      bool use24h = true,
    }) async {
      tester.platformDispatcher.alwaysUse24HourFormatTestValue = use24h;
      addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
      late BuildContext captured;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              captured = context;
              return const SizedBox();
            },
          ),
        ),
      );
      return captured;
    }

    testWidgets('formatReminderTime follows the device format', (tester) async {
      var context = await contextIn(tester, const Locale('pt'));
      expect(formatReminderTime(context, morning), '07:30');
      context = await contextIn(tester, const Locale('en'), use24h: false);
      expect(formatReminderTime(context, morning), '7:30 AM');
    });

    testWidgets('habitSubtitle adds the reminder part', (tester) async {
      final context = await contextIn(tester, const Locale('pt'));
      expect(
        habitSubtitle(context, mwf(reminder: morning)),
        'Seg, Qua, Sex · lembrete às 07:30',
      );
      expect(habitSubtitle(context, mwf()), 'Seg, Qua, Sex');
    });

    testWidgets('an archived habit has no reminder part', (tester) async {
      final context = await contextIn(tester, const Locale('pt'));
      expect(
        habitSubtitle(context, mwf(reminder: morning, archived: true)),
        'Seg, Qua, Sex',
      );
    });
  });
}
