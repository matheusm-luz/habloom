import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';

void main() {
  group('state and remaining', () {
    final cases = <(DailyProgress, DayProgressState, int)>[
      (const DailyProgress(done: 0, total: 5), DayProgressState.notStarted, 5),
      (const DailyProgress(done: 2, total: 5), DayProgressState.inProgress, 3),
      (const DailyProgress(done: 5, total: 5), DayProgressState.complete, 0),
      (const DailyProgress(done: 0, total: 0), DayProgressState.notStarted, 0),
    ];
    for (final (progress, state, remaining) in cases) {
      test('${progress.done}/${progress.total}', () {
        expect(progress.state, state);
        expect(progress.remaining, remaining);
      });
    }
  });

  test('value is done / total, 0 when there is nothing', () {
    expect(const DailyProgress(done: 2, total: 5).value, 0.4);
    expect(const DailyProgress(done: 0, total: 0).value, 0);
  });

  group('justCompleted', () {
    const full = DailyProgress(done: 3, total: 3);
    final cases = <(String, DailyProgress?, DailyProgress, bool)>[
      ('null -> 3/3 (opened on a complete day)', null, full, false),
      ('2/3 -> 3/3', const DailyProgress(done: 2, total: 3), full, true),
      (
        '3/4 -> 3/3 (a habit removed)',
        const DailyProgress(done: 3, total: 4),
        full,
        false,
      ),
      ('3/3 -> 2/3', full, const DailyProgress(done: 2, total: 3), false),
      ('3/3 -> 3/3', full, full, false),
    ];
    for (final (description, previous, next, expected) in cases) {
      test(description, () {
        expect(DailyProgress.justCompleted(previous, next), expected);
      });
    }
  });
}
