import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/metrics/domain/completion_tally.dart';
import 'package:habloom/features/metrics/domain/date_range.dart';
import 'package:habloom/features/metrics/domain/tracked_habit.dart';

import '../../../helpers/metrics.dart';

void main() {
  // Thursday.
  final today = LocalDate(2026, 10, 15);
  final yesterday = today.minusDays(1);
  final tomorrow = today.plusDays(1);

  group('AC1: tallyOn', () {
    final cases = <(String, bool, LocalDate, bool, CompletionTally)>[
      ('past, counting, checked', true, yesterday, true, _t(1, 1)),
      ('past, counting, unchecked', true, yesterday, false, _t(0, 1)),
      ('today, checked', true, today, true, _t(1, 1)),
      ('today, unchecked', true, today, false, CompletionTally.zero),
      ('tomorrow, checked', true, tomorrow, true, CompletionTally.zero),
      ('not counting, checked', false, yesterday, true, CompletionTally.zero),
      (
        'not counting, unchecked',
        false,
        yesterday,
        false,
        CompletionTally.zero,
      ),
    ];
    for (final (name, counts, date, checked, expected) in cases) {
      test(name, () {
        final habit = TrackedHabit(
          id: 'h',
          countsOn: (_) => counts,
          completedDates: checked ? {date} : const {},
        );
        expect(habit.tallyOn(date, today), expected);
      });
    }
  });

  test('tallyIn sums the range, ignoring days after today', () {
    final habit = trackedDaily(
      'h',
      completed: {today.minusDays(2), today, tomorrow},
    );
    final range = DateRange(today.minusDays(3), today.plusDays(2));
    // 12, 13 (done), 14, 15 (done, today); 16 and 17 never count.
    expect(habit.tallyIn(range, today), _t(2, 4));
  });
}

CompletionTally _t(int done, int counted) =>
    CompletionTally(done: done, counted: counted);
