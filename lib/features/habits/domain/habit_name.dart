/// Rules for a habit's name: trimmed, 1 to [maxLength] characters.
abstract final class HabitName {
  static const int maxLength = 60;

  /// [raw] without leading and trailing whitespace. This is what gets saved.
  static String normalize(String raw) => raw.trim();

  /// Whether [raw], once normalized, is a valid name.
  static bool isValid(String raw) {
    final length = normalize(raw).length;
    return length >= 1 && length <= maxLength;
  }
}
