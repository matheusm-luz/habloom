import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';

void main() {
  // The plan's icon table, in order. Keys are persisted: never change them.
  const table = <(String, HabitAccent)>[
    ('walk', HabitAccent.green),
    ('water', HabitAccent.blue),
    ('workout', HabitAccent.orange),
    ('cycling', HabitAccent.teal),
    ('food', HabitAccent.green),
    ('health', HabitAccent.rose),
    ('meditation', HabitAccent.green),
    ('mind', HabitAccent.purple),
    ('sleep', HabitAccent.indigo),
    ('wakeUp', HabitAccent.ochre),
    ('journal', HabitAccent.purple),
    ('medication', HabitAccent.rose),
    ('reading', HabitAccent.purple),
    ('study', HabitAccent.blue),
    ('languages', HabitAccent.blue),
    ('coding', HabitAccent.indigo),
    ('music', HabitAccent.rose),
    ('art', HabitAccent.orange),
    ('savings', HabitAccent.ochre),
    ('finances', HabitAccent.ochre),
    ('cleaning', HabitAccent.teal),
    ('plants', HabitAccent.green),
    ('home', HabitAccent.teal),
    ('wellbeing', HabitAccent.orange),
  ];

  test('has 24 icons', () {
    expect(HabitIcon.values, hasLength(24));
  });

  test('keys are unique and match the plan table in order', () {
    final keys = HabitIcon.values.map((icon) => icon.key).toList();
    expect(keys.toSet(), hasLength(keys.length));
    expect(keys, table.map((row) => row.$1).toList());
  });

  test("each icon's accent matches the plan table", () {
    for (final (index, icon) in HabitIcon.values.indexed) {
      expect(icon.accent, table[index].$2, reason: icon.key);
    }
  });

  test('fromKey round-trips every key', () {
    for (final icon in HabitIcon.values) {
      expect(HabitIcon.fromKey(icon.key), icon);
    }
  });

  test('fromKey returns null for an unknown key', () {
    expect(HabitIcon.fromKey('rocket'), isNull);
    expect(HabitIcon.fromKey(''), isNull);
  });

  test('the default icon is walk', () {
    expect(HabitIcon.defaultIcon, HabitIcon.walk);
  });
}
