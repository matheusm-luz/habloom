/// A step of the first-run flow, in the order they are shown.
enum OnboardingStep {
  welcome('welcome'),
  streakShield('streakShield'),
  firstHabit('firstHabit'),
  notifications('notifications');

  new(this.key);

  /// The stable name stored in `onboarding.progress`. Never rename it.
  final String key;

  /// The step stored as [key], or `null` when no step has that key.
  static OnboardingStep? fromKey(String key) {
    for (final step in values) {
      if (step.key == key) return step;
    }
    return null;
  }
}
