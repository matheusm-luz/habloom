import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/year_month.dart';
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
}
