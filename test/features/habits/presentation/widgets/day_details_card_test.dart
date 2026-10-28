import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/agenda/domain/agenda_page.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/widgets/check_toggle.dart';
import 'package:habloom/features/habits/presentation/widgets/day_details_card.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  final instant = DateTime.utc(2026, 10);
  final toggled = <String>[];
  final opened = <String>[];

  setUp(() {
    toggled.clear();
    opened.clear();
  });

  Habit habit(String name, {bool archived = false}) => Habit(
    id: name,
    name: name,
    icon: HabitIcon.reading,
    schedule: const DailySchedule(),
    startDate: LocalDate(2026, 10, 1),
    sortOrder: 0,
    createdAt: instant,
    updatedAt: instant,
    archivedAt: archived ? instant : null,
  );

  DayDetails details(
    int day,
    List<AgendaRow> rows, {
    bool isToday = false,
    bool isFuture = false,
  }) {
    final done = rows.where((r) => r.state == AgendaRowState.done).length;
    return DayDetails(
      day: GardenDay(
        date: LocalDate(2026, 10, day),
        isToday: isToday,
        isFuture: isFuture,
        progress: DailyProgress(done: done, total: rows.length),
        level: isFuture ? null : GardenLevel.of(done: done, total: rows.length),
      ),
      rows: rows,
    );
  }

  AgendaRow row(String name, AgendaRowState state, {bool editable = false}) =>
      AgendaRow(habit: habit(name), state: state, editable: editable);

  Future<void> pump(WidgetTester tester, DayDetails? value) => pumpLocalized(
    tester,
    SingleChildScrollView(
      child: DayDetailsCard(
        details: value,
        onToggle: (h) => toggled.add(h.name),
        onOpen: (h) => opened.add(h.name),
      ),
    ),
  );

  Color? nameColor(WidgetTester tester, String name) =>
      tester.widget<Text>(find.text(name)).style?.color;

  testWidgets('past day: title, count, rows in order, done and missed', (
    tester,
  ) async {
    await pump(
      tester,
      details(14, [
        row('A', AgendaRowState.done),
        row('B', AgendaRowState.missed),
        row('C', AgendaRowState.done),
        row('D', AgendaRowState.done),
        row('E', AgendaRowState.missed),
      ]),
    );
    expect(find.text('Quarta, 14 de outubro'), findsOneWidget);
    expect(find.text('3 de 5'), findsOneWidget);
    final names = [
      for (final r in tester.widgetList<DayDetailsRow>(
        find.byType(DayDetailsRow),
      ))
        r.row.habit.name,
    ];
    expect(names, ['A', 'B', 'C', 'D', 'E']);
    expect(
      tester
          .widgetList<CheckCircle>(find.byType(CheckCircle))
          .where((c) => c.checked),
      hasLength(3),
    );
    expect(nameColor(tester, 'B'), AppColors.textSecondary);
    expect(nameColor(tester, 'A'), AppColors.textPrimary);
    expect(find.text('Toque no círculo para marcar'), findsNothing);
  });

  testWidgets('today: title and pending circles', (tester) async {
    await pump(
      tester,
      details(15, [row('Ler', AgendaRowState.pending)], isToday: true),
    );
    expect(find.text('Hoje, 15 de outubro'), findsOneWidget);
    expect(find.text('0 de 1'), findsOneWidget);
    expect(tester.widget<CheckCircle>(find.byType(CheckCircle)).checked, false);
  });

  testWidgets('editable rows use CheckToggle and show the hint', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      details(14, [
        row('Ler', AgendaRowState.missed, editable: true),
        row('Correr', AgendaRowState.done, editable: true),
      ]),
    );
    expect(find.byType(CheckToggle), findsNWidgets(2));
    expect(find.text('Toque no círculo para marcar'), findsOneWidget);
    expect(find.bySemanticsLabel('Marcar como feito: Ler'), findsOneWidget);
    expect(find.bySemanticsLabel('Desmarcar: Correr'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('read-only rows are not buttons and announce their state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      details(7, [
        row('Ler', AgendaRowState.done),
        row('Correr', AgendaRowState.missed),
      ]),
    );
    expect(find.byType(CheckToggle), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Ler: cumprido')),
      matchesSemantics(label: 'Ler: cumprido'),
    );
    expect(find.bySemanticsLabel('Correr: não cumprido'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a read-only today row announces "pendente"', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      details(15, [row('Ler', AgendaRowState.pending)], isToday: true),
    );
    expect(find.bySemanticsLabel('Ler: pendente'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('future: "N programados", decorative circle, no hint', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      details(20, [
        row('Ler', AgendaRowState.scheduled),
        row('Correr', AgendaRowState.scheduled),
      ], isFuture: true),
    );
    expect(find.text('2 programados'), findsOneWidget);
    expect(find.byType(CheckToggle), findsNothing);
    expect(find.text('Toque no círculo para marcar'), findsNothing);
    expect(
      tester
          .widgetList<CheckCircle>(find.byType(CheckCircle))
          .map((c) => c.muted),
      everyElement(isTrue),
    );
    expect(find.bySemanticsLabel(RegExp('Ler: ')), findsNothing);

    await pump(
      tester,
      details(20, [row('Ler', AgendaRowState.scheduled)], isFuture: true),
    );
    expect(find.text('1 programado'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('archived row shows "Arquivado"', (tester) async {
    await pump(
      tester,
      details(5, [
        AgendaRow(
          habit: habit('Ler', archived: true),
          state: AgendaRowState.done,
          editable: false,
        ),
      ]),
    );
    expect(find.text('Arquivado'), findsOneWidget);
  });

  testWidgets('no details: tap a day', (tester) async {
    await pump(tester, null);
    expect(find.text('Toque em um dia para ver seus hábitos.'), findsOneWidget);
  });

  testWidgets('no rows: no habit on this day, no count', (tester) async {
    await pump(tester, details(14, const []));
    expect(find.text('Nenhum hábito programado neste dia.'), findsOneWidget);
    expect(find.textContaining(' de 0'), findsNothing);
  });

  testWidgets('circle toggles, name area opens', (tester) async {
    await pump(
      tester,
      details(14, [row('Ler', AgendaRowState.missed, editable: true)]),
    );
    await tester.tap(find.byType(CheckToggle));
    expect(toggled, ['Ler']);
    expect(opened, isEmpty);
    await tester.tap(find.text('Ler'));
    expect(opened, ['Ler']);
    expect(toggled, ['Ler']);
  });
}
