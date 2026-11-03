import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/metrics/domain/completion_tally.dart';

void main() {
  group('AC2: completionPercent', () {
    final cases = <(int, int, int?)>[
      (0, 0, null),
      (0, 3, 0),
      (3, 3, 100),
      (1, 8, 13),
      (1, 3, 33),
      (2, 3, 67),
      (5, 8, 63),
      (1, 200, 1),
      (1, 201, 0),
    ];
    for (final (done, counted, expected) in cases) {
      test('$done of $counted → $expected', () {
        expect(completionPercent(done, counted), expected);
      });
    }
  });

  group('CompletionTally', () {
    test('zero is 0 of 0 with no percent', () {
      expect((CompletionTally.zero.done, CompletionTally.zero.counted), (0, 0));
      expect(CompletionTally.zero.percent, isNull);
    });

    test('+ adds both fields', () {
      expect(
        const CompletionTally(done: 1, counted: 2) +
            const CompletionTally(done: 3, counted: 5),
        const CompletionTally(done: 4, counted: 7),
      );
    });

    test('percent uses completionPercent', () {
      expect(const CompletionTally(done: 5, counted: 8).percent, 63);
    });

    test('has value equality', () {
      expect(
        const CompletionTally(done: 1, counted: 2).hashCode,
        const CompletionTally(done: 1, counted: 2).hashCode,
      );
      expect(
        const CompletionTally(done: 1, counted: 2),
        isNot(const CompletionTally(done: 2, counted: 2)),
      );
    });
  });
}
