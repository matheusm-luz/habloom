import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/widgets/flower_icon.dart';
import 'package:habloom/features/habits/presentation/agenda_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/check_toggle.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';

import '../../../helpers/agenda.dart';
import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = createTestDatabase());

  // Thursday 2026-10-15 is the default test date.
  LocalDate oct(int day) => LocalDate(2026, 10, day);

  /// Five daily habits since 2026-10-01 ("Ler" first), three of them done on
  /// the 14th and "Ler" done on the 13th; then opens the Agenda.
  Future<void> seedAndOpen(WidgetTester tester, {double width = 412}) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      for (final (name, done) in [
        ('Ler', true),
        ('Correr', true),
        ('Meditar', true),
        ('Água', false),
        ('Dormir', false),
      ]) {
        final habit = await seedHabit(db, name: name);
        await seedCheckIns(db, habit, [
          if (done) oct(14),
          if (name == 'Ler') oct(13),
        ]);
      }
    });
    await pumpHabloomApp(tester, database: db);
    await openAgenda(tester);
  }

  Future<void> tapDay(WidgetTester tester, LocalDate date) async {
    await tester.tap(findDayCell(date));
    await settle(tester);
  }

  testWidgets('AC16: cells announce date, progress and level', (tester) async {
    final handle = tester.ensureSemantics();
    await seedAndOpen(tester);

    expect(
      tester.getSemantics(findDayCell(oct(14))),
      matchesSemantics(
        label: 'Quarta, 14 de outubro: 3 de 5 hábitos, folhas',
        isButton: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(findDayCell(oct(15))),
      matchesSemantics(
        label: 'Hoje, Quinta, 15 de outubro: 0 de 5 hábitos, terra',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(findDayCell(LocalDate(2026, 10, 16))),
      matchesSemantics(
        label: 'Sexta, 16 de outubro: 5 hábitos programados',
        isButton: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('AC16: a date with no habit says so', (tester) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => seedHabit(db, name: 'Ler', startDate: oct(10)));
    await pumpHabloomApp(tester, database: db);
    await openAgenda(tester);
    expect(
      tester.getSemantics(findDayCell(oct(9))),
      matchesSemantics(
        label: 'Sexta, 9 de outubro: nenhum hábito programado',
        isButton: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('AC16: cell targets are ≥ 48 dp tall and span the column', (
    tester,
  ) async {
    await seedAndOpen(tester);
    final cells = find.byType(GardenDayCell);
    expect(cells, findsNWidgets(31));
    final first = tester.getRect(findDayCell(oct(5)));
    final next = tester.getRect(findDayCell(oct(6)));
    // Adjacent columns touch: each target is as wide as its column.
    expect(next.left, moreOrLessEquals(first.right));
    for (final element in cells.evaluate()) {
      final size = tester.getSize(find.byWidget(element.widget));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, moreOrLessEquals(first.width));
    }
  });

  testWidgets('AC16: month buttons and circles are labelled', (tester) async {
    final handle = tester.ensureSemantics();
    await seedAndOpen(tester);

    for (final label in ['Mês anterior', 'Próximo mês']) {
      final button = find.ancestor(
        of: find.byTooltip(label),
        matching: find.byType(IconButton),
      );
      expect(tester.getSize(button), const Size(48, 48));
      expect(tester.getSemantics(button).getSemanticsData().tooltip, label);
    }

    await tapDay(tester, oct(14));
    expect(find.bySemanticsLabel('Desmarcar: Ler'), findsOneWidget);
    expect(find.bySemanticsLabel('Marcar como feito: Água'), findsOneWidget);
    for (final toggle in find.byType(CheckToggle).evaluate()) {
      expect(tester.getSize(find.byWidget(toggle.widget)), const Size(48, 48));
    }

    // 2026-10-07 is outside the window: read-only circles.
    await tapDay(tester, oct(7));
    expect(find.byType(CheckToggle), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Ler: não cumprido')),
      matchesSemantics(label: 'Ler: não cumprido'),
    );
    handle.dispose();
  });

  testWidgets('a read-only done circle reads "cumprido"', (tester) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final habit = await seedHabit(db, name: 'Ler');
      await seedCheckIns(db, habit, [oct(2)]);
    });
    await pumpHabloomApp(tester, database: db);
    await openAgenda(tester);
    await tapDay(tester, oct(2));
    expect(find.bySemanticsLabel('Ler: cumprido'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the flower accent is decorative', (tester) async {
    await seedAndOpen(tester);
    final flowers = find.descendant(
      of: find.byType(AgendaScreen),
      matching: find.byType(FlowerIcon),
    );
    expect(flowers, findsWidgets);
    for (final flower in flowers.evaluate()) {
      expect(
        find.descendant(
          of: find.byWidget(flower.widget),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('meets the tap target, label and contrast guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await seedAndOpen(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tapDay(tester, oct(14));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('at 360 dp: no overflow, cell targets 52 dp tall', (
    tester,
  ) async {
    await seedAndOpen(tester, width: 360);
    expect(tester.takeException(), isNull);
    for (final element in find.byType(GardenDayCell).evaluate()) {
      expect(tester.getSize(find.byWidget(element.widget)).height, 52);
    }
    await tapDay(tester, oct(14));
    expect(tester.takeException(), isNull);
  });
}
