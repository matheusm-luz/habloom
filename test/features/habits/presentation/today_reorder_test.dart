import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_card.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_section.dart';

import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/scrolling.dart';
import '../../../helpers/test_database.dart';

void main() {
  // Thursday 2026-10-15 is the default test date.
  final notThursday = Schedule.fromWeekdays(const {DateTime.monday});

  late AppDatabase db;
  setUp(() => db = createTestDatabase());

  Future<void> seed(
    WidgetTester tester,
    AppDatabase into,
    String name, {
    Schedule schedule = const DailySchedule(),
    bool archived = false,
  }) => tester.runAsync(
    () => seedHabit(into, name: name, schedule: schedule, archived: archived),
  );

  Future<void> seedABC(WidgetTester tester, AppDatabase into) async {
    for (final name in ['A', 'B', 'C']) {
      await seed(tester, into, name);
    }
  }

  List<String> cardNames(WidgetTester tester) => [
    for (final card in tester.widgetList<HabitCard>(find.byType(HabitCard)))
      card.habit.name,
  ];

  Future<List<String>> storedOrder(
    WidgetTester tester,
    AppDatabase from,
  ) async {
    final rows = await tester.runAsync(
      () =>
          (from.select(from.habits)
                ..where((h) => h.deletedAt.isNull())
                ..orderBy([(h) => OrderingTerm.asc(h.sortOrder)]))
              .get(),
    );
    return [for (final row in rows!) row.name];
  }

  Finder card(String name) =>
      find.descendant(of: find.byType(HabitCard), matching: find.text(name));

  /// Long-presses the card [name] and drops it just above the card [above].
  Future<void> dragAbove(WidgetTester tester, String name, String above) async {
    final start = tester.getCenter(card(name));
    final target = tester.getTopLeft(
      find.ancestor(of: card(above), matching: find.byType(HabitCard)),
    );
    final gesture = await tester.startGesture(start);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    final distance = target.dy - start.dy - 8;
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, distance / 10));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await settle(tester);
  }

  SemanticsNode cardNode(WidgetTester tester, String name) =>
      tester.getSemantics(card(name));

  bool hasAction(WidgetTester tester, String name, String action) =>
      cardNode(
        tester,
        name,
      ).getSemanticsData().customSemanticsActionIds!.contains(
        CustomSemanticsAction.getIdentifier(
          CustomSemanticsAction(label: action),
        ),
      );

  Future<void> performAction(
    WidgetTester tester,
    String name,
    String action,
  ) async {
    final node = cardNode(tester, name);
    node.owner!.performAction(
      node.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: action)),
    );
    await settle(tester);
  }

  testWidgets('dragging C above A gives C, A, B', (tester) async {
    await seedABC(tester, db);
    await pumpHabloomApp(tester, database: db);
    expect(cardNames(tester), ['A', 'B', 'C']);

    await dragAbove(tester, 'C', 'A');

    expect(cardNames(tester), ['C', 'A', 'B']);
    expect(await storedOrder(tester, db), ['C', 'A', 'B']);
  });

  testWidgets('the new order survives an app restart', (tester) async {
    final dir = Directory.systemTemp.createTempSync('habloom_reorder_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/habloom.sqlite');

    final first = createFileTestDatabase(file);
    await seedABC(tester, first);
    await pumpHabloomApp(tester, database: first);
    await dragAbove(tester, 'C', 'A');
    expect(cardNames(tester), ['C', 'A', 'B']);

    // Restart: dispose the app, then open the same file again.
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(first.close);
    await pumpHabloomApp(tester, database: createFileTestDatabase(file));
    await settle(tester);

    expect(cardNames(tester), ['C', 'A', 'B']);
  });

  testWidgets('"Mover para cima" and "Mover para baixo" reorder the cards', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await seedABC(tester, db);
    await pumpHabloomApp(tester, database: db);

    await performAction(tester, 'C', 'Mover para cima');
    expect(cardNames(tester), ['A', 'C', 'B']);
    await performAction(tester, 'C', 'Mover para cima');
    expect(cardNames(tester), ['C', 'A', 'B']);
    expect(await storedOrder(tester, db), ['C', 'A', 'B']);

    await performAction(tester, 'C', 'Mover para baixo');
    await performAction(tester, 'C', 'Mover para baixo');
    expect(cardNames(tester), ['A', 'B', 'C']);
    expect(await storedOrder(tester, db), ['A', 'B', 'C']);
    semantics.dispose();
  });

  testWidgets('the first card cannot move up, the last cannot move down', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await seedABC(tester, db);
    await pumpHabloomApp(tester, database: db);

    expect(hasAction(tester, 'A', 'Mover para cima'), isFalse);
    expect(hasAction(tester, 'A', 'Mover para baixo'), isTrue);
    expect(hasAction(tester, 'B', 'Mover para cima'), isTrue);
    expect(hasAction(tester, 'B', 'Mover para baixo'), isTrue);
    expect(hasAction(tester, 'C', 'Mover para cima'), isTrue);
    expect(hasAction(tester, 'C', 'Mover para baixo'), isFalse);
    semantics.dispose();
  });

  testWidgets('rows in "Outros dias" and "Arquivados" do not drag', (
    tester,
  ) async {
    await seed(tester, db, 'A');
    await seed(tester, db, 'X', schedule: notThursday);
    await seed(tester, db, 'Z', archived: true);
    await pumpHabloomApp(tester, database: db);
    // The progress card pushes the sections below the fold.
    await revealAndTap(tester, find.text('Outros dias (1)'));
    await revealAndTap(tester, find.text('Arquivados (1)'));

    for (final name in ['X', 'Z']) {
      final row = find.descendant(
        of: find.byType(HabitSection),
        matching: find.text(name),
      );
      await reveal(tester, row);
      final gesture = await tester.startGesture(tester.getCenter(row));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, -200));
      await tester.pump();
      await gesture.up();
      await settle(tester);
    }

    expect(cardNames(tester), ['A']);
    expect(await storedOrder(tester, db), ['A', 'X', 'Z']);
  });

  testWidgets('reordering A and B keeps hidden X in place', (tester) async {
    await seed(tester, db, 'A');
    await seed(tester, db, 'X', schedule: notThursday);
    await seed(tester, db, 'B');
    await pumpHabloomApp(tester, database: db);
    expect(cardNames(tester), ['A', 'B']);

    await dragAbove(tester, 'B', 'A');

    expect(cardNames(tester), ['B', 'A']);
    expect(await storedOrder(tester, db), ['B', 'A', 'X']);
  });
}
