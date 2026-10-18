/// The fixed accent color family of a habit, picked by its icon.
///
/// The presentation layer maps each accent to theme colors (foreground and
/// tint). The user never chooses it directly.
enum HabitAccent { green, blue, purple, indigo, orange, teal, rose, ochre }

/// The curated set of habit icons, in picker order (4 rows of 6).
///
/// [key] is stored in the database (`icon_key`), so it never changes once
/// shipped. The presentation layer maps each icon to its `IconData` and its
/// localized label.
enum HabitIcon {
  walk('walk', HabitAccent.green),
  water('water', HabitAccent.blue),
  workout('workout', HabitAccent.orange),
  cycling('cycling', HabitAccent.teal),
  food('food', HabitAccent.green),
  health('health', HabitAccent.rose),
  meditation('meditation', HabitAccent.green),
  mind('mind', HabitAccent.purple),
  sleep('sleep', HabitAccent.indigo),
  wakeUp('wakeUp', HabitAccent.ochre),
  journal('journal', HabitAccent.purple),
  medication('medication', HabitAccent.rose),
  reading('reading', HabitAccent.purple),
  study('study', HabitAccent.blue),
  languages('languages', HabitAccent.blue),
  coding('coding', HabitAccent.indigo),
  music('music', HabitAccent.rose),
  art('art', HabitAccent.orange),
  savings('savings', HabitAccent.ochre),
  finances('finances', HabitAccent.ochre),
  cleaning('cleaning', HabitAccent.teal),
  plants('plants', HabitAccent.green),
  home('home', HabitAccent.teal),
  wellbeing('wellbeing', HabitAccent.orange);

  new(this.key, this.accent);

  /// The stable value stored in `icon_key`.
  final String key;

  final HabitAccent accent;

  /// The icon preselected on a new habit.
  static const HabitIcon defaultIcon = HabitIcon.walk;

  static final Map<String, HabitIcon> _byKey = {
    for (final icon in values) icon.key: icon,
  };

  /// The icon stored as [key], or `null` if no icon has that key.
  static HabitIcon? fromKey(String key) => _byKey[key];
}
