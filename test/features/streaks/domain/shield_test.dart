import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/streaks/domain/shield.dart';

void main() {
  group('ShieldLevel.forStreak', () {
    final cases = <(int, ShieldLevel?)>[
      (0, null),
      (1, ShieldLevel.sprouting),
      (20, ShieldLevel.sprouting),
      (21, ShieldLevel.growing),
      (65, ShieldLevel.growing),
      (66, ShieldLevel.formed),
      (400, ShieldLevel.formed),
    ];

    for (final (streak, level) in cases) {
      test('$streak -> $level', () {
        expect(ShieldLevel.forStreak(streak), level);
      });
    }

    test('a negative streak throws', () {
      expect(() => ShieldLevel.forStreak(-1), throwsArgumentError);
    });
  });

  test('size is 2 / 3 / 4', () {
    expect(ShieldLevel.sprouting.size, 2);
    expect(ShieldLevel.growing.size, 3);
    expect(ShieldLevel.formed.size, 4);
  });
}
