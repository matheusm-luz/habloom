import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/metrics/domain/date_range.dart';

/// The periods of the Metrics tab.
enum MetricsPeriod {
  /// The last 7 days, one bucket per day.
  week,

  /// The last 6 Monday–Sunday weeks, one bucket per week.
  month,

  /// The last 12 calendar months, one bucket per month.
  year,
}

/// The buckets (chart points) of [period] on [today], oldest first. The last
/// bucket contains [today]; its later dates never count.
List<DateRange> bucketsOf(MetricsPeriod period, LocalDate today) =>
    _buckets(period, today, 0);

/// The buckets of the same-length period right before [bucketsOf].
List<DateRange> previousBucketsOf(MetricsPeriod period, LocalDate today) =>
    _buckets(period, today, 1);

/// The range from the first date of the first bucket to the last date of the
/// last one.
DateRange spanOf(List<DateRange> buckets) =>
    DateRange(buckets.first.first, buckets.last.last);

const _weekDays = 7;
const _monthWeeks = 6;
const _yearMonths = 12;

/// The buckets of the period [back] periods before the current one.
List<DateRange> _buckets(MetricsPeriod period, LocalDate today, int back) {
  switch (period) {
    case MetricsPeriod.week:
      final first = today.minusDays(_weekDays * (back + 1) - 1);
      return List.unmodifiable([
        for (var i = 0; i < _weekDays; i++)
          DateRange(first.plusDays(i), first.plusDays(i)),
      ]);
    case MetricsPeriod.month:
      final first = today.mondayOfWeek.minusDays(
        _weekDays * (_monthWeeks * (back + 1) - 1),
      );
      return List.unmodifiable([
        for (var i = 0; i < _monthWeeks; i++)
          DateRange(
            first.plusDays(_weekDays * i),
            first.plusDays(_weekDays * i + _weekDays - 1),
          ),
      ]);
    case MetricsPeriod.year:
      final first = YearMonth.of(today)
          .plusMonths(-(_yearMonths * (back + 1) - 1));
      return List.unmodifiable([
        for (var i = 0; i < _yearMonths; i++)
          DateRange(first.plusMonths(i).firstDay, first.plusMonths(i).lastDay),
      ]);
  }
}
