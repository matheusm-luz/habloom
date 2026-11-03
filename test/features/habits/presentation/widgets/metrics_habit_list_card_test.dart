import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/habit_accent_colors.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/widgets/flame_icon.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/metrics_board.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_habit_list_card.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  final instant = DateTime.utc(2026, 10);

  Habit habit(String name, {HabitIcon icon = HabitIcon.reading}) => Habit(
    id: name,
    name: name,
    icon: icon,
    schedule: const DailySchedule(),
    startDate: LocalDate(2026, 10, 1),
    sortOrder: 0,
    createdAt: instant,
    updatedAt: instant,
  );

  final ler = MetricsHabitRow(
    habit: habit('Ler 10 páginas'),
    percent: 92,
    streak: 35,
  );
  final empty = MetricsHabitRow(
    habit: habit('Meditar', icon: HabitIcon.meditation),
    percent: null,
    streak: 0,
  );

  Future<List<Habit>> pump(
    WidgetTester tester,
    List<MetricsHabitRow> rows, {
    double width = 380,
  }) async {
    final opened = <Habit>[];
    await pumpLocalized(
      tester,
      SizedBox(
        width: width,
        child: MetricsHabitListCard(rows: rows, onOpen: opened.add),
      ),
    );
    return opened;
  }

  Finder rowOf(String name) => find.ancestor(
    of: find.text(name),
    matching: find.byType(MetricsHabitRowTile),
  );

  FractionallySizedBox barOf(WidgetTester tester, String name) => tester.widget(
    find.descendant(
      of: rowOf(name),
      matching: find.byType(FractionallySizedBox),
    ),
  );

  testWidgets('lists the rows in the given order', (tester) async {
    await pump(tester, [empty, ler]);
    expect(find.text('Por hábito'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Meditar')).dy,
      lessThan(tester.getTopLeft(find.text('Ler 10 páginas')).dy),
    );
  });

  testWidgets('a row shows its streak, rate and accent bar', (tester) async {
    await pump(tester, [ler]);
    expect(
      find.descendant(
        of: rowOf('Ler 10 páginas'),
        matching: find.byType(FlameIcon),
      ),
      findsOneWidget,
    );
    expect(find.text('35'), findsOneWidget);
    expect(find.text('92%'), findsOneWidget);
    final bar = barOf(tester, 'Ler 10 páginas');
    expect(bar.widthFactor, 0.92);
    final fill = (bar.child! as DecoratedBox).decoration as BoxDecoration;
    expect(
      fill.color,
      HabitAccentColors.light.foreground(HabitIcon.reading.accent),
    );
  });

  testWidgets('an empty row has a dash, no flame and an empty bar', (
    tester,
  ) async {
    await pump(tester, [empty]);
    expect(find.text('—'), findsOneWidget);
    expect(find.byType(FlameIcon), findsNothing);
    expect(barOf(tester, 'Meditar').widthFactor, 0);
  });

  testWidgets('a long name ellipsizes at 360 dp', (tester) async {
    await pump(tester, [
      MetricsHabitRow(
        habit: habit('Praticar violão por trinta minutos todos os dias'),
        percent: 100,
        streak: 120,
      ),
    ], width: 360 - 2 * 16);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rows are 48 dp buttons with a summary label', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, [ler, empty]);
    expect(
      tester.getSize(rowOf('Ler 10 páginas')).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSemantics(rowOf('Ler 10 páginas')),
      matchesSemantics(
        label:
            'Ler 10 páginas: 92% de conclusão, sequência de 35 dias. '
            'Abrir detalhes.',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      find.bySemanticsLabel(
        'Meditar: sem dados de conclusão, sem sequência. Abrir detalhes.',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('a single row is its own node', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, [ler]);
    expect(
      find.bySemanticsLabel(
        'Ler 10 páginas: 92% de conclusão, sequência de 35 dias. '
        'Abrir detalhes.',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('tapping a row opens its habit', (tester) async {
    final opened = await pump(tester, [ler, empty]);
    await tester.tap(find.text('Meditar'));
    expect(opened, [empty.habit]);
  });

  testWidgets('no rows: "Nenhum hábito ativo."', (tester) async {
    await pump(tester, const []);
    expect(find.text('Nenhum hábito ativo.'), findsOneWidget);
  });
}
