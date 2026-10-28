import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';

void main() {
  group('GardenLevel.of', () {
    for (final (done, total, level) in [
      (0, 3, GardenLevel.soil),
      (0, 0, GardenLevel.soil),
      (1, 3, GardenLevel.sprout),
      (2, 5, GardenLevel.sprout),
      (1, 10, GardenLevel.sprout),
      (1, 2, GardenLevel.leaves),
      (2, 4, GardenLevel.leaves),
      (3, 5, GardenLevel.leaves),
      (4, 5, GardenLevel.leaves),
      (1, 1, GardenLevel.flower),
      (5, 5, GardenLevel.flower),
    ]) {
      test('$done of $total is ${level.name}', () {
        expect(GardenLevel.of(done: done, total: total), level);
      });
    }
  });

  test('thresholds', () {
    expect(GardenThresholds.sproutMinDone, 1);
    expect(GardenThresholds.leavesMinFraction, 0.5);
  });
}
