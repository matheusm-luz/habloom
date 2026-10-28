/// The tunable thresholds of [GardenLevel]. Changing them changes no stored
/// data: levels are derived from check-ins.
abstract final class GardenThresholds {
  /// Habits done for a day to reach [GardenLevel.sprout].
  static const int sproutMinDone = 1;

  /// Share of the day's habits done (inclusive) for [GardenLevel.leaves].
  static const double leavesMinFraction = 0.5;
}

/// How far a day's garden has grown, from its daily progress.
enum GardenLevel {
  soil,
  sprout,
  leaves,
  flower;

  /// The level of a day with [done] of [total] habits done.
  static GardenLevel of({required int done, required int total}) {
    if (total >= 1 && done >= total) return GardenLevel.flower;
    if (done >= GardenThresholds.sproutMinDone &&
        done >= total * GardenThresholds.leavesMinFraction) {
      return GardenLevel.leaves;
    }
    if (done >= GardenThresholds.sproutMinDone) return GardenLevel.sprout;
    return GardenLevel.soil;
  }
}
