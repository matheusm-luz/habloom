import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/agenda/domain/agenda_page.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/agenda/domain/month_grid.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_calendar_card.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_day_cell.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  final tapped = <LocalDate>[];
  final today = LocalDate(2026, 10, 15);

  setUp(tapped.clear);

  final cells = [
    for (final date in monthGridCells(YearMonth(2026, 10)))
      if (date == null)
        null
      else
        GardenDay(
          date: date,
          isToday: date == today,
          isFuture: date.isAfter(today),
          progress: const DailyProgress(done: 1, total: 2),
          level: date.isAfter(today) ? null : GardenLevel.leaves,
        ),
  ];

  Future<void> pump(WidgetTester tester) => pumpLocalized(
    tester,
    SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GardenCalendarCard(
        cells: cells,
        selected: today,
        onSelect: tapped.add,
      ),
    ),
  );

  Finder cellOf(int day) => find.byWidgetPredicate(
    (w) => w is GardenDayCell && w.day.date == LocalDate(2026, 10, day),
  );

  testWidgets('weekday header S T Q Q S S D', (tester) async {
    await pump(tester);
    final header = find.descendant(
      of: find.byType(GardenCalendarCard),
      matching: find.byType(ExcludeSemantics),
    );
    final letters = [
      for (final text in tester.widgetList<Text>(
        find.descendant(of: header.first, matching: find.byType(Text)),
      ))
        text.data,
    ];
    expect(letters, ['S', 'T', 'Q', 'Q', 'S', 'S', 'D']);
  });

  testWidgets('October 2026: 31 cells, the 1st in the Thursday column', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byType(GardenDayCell), findsNWidgets(31));
    // Monday 5 Oct is the first cell of the second row; 3 empty slots
    // (Mon–Wed) come before the 1st.
    final columnWidth = tester.getSize(cellOf(5)).width;
    expect(
      tester.getTopLeft(cellOf(1)).dx - tester.getTopLeft(cellOf(5)).dx,
      moreOrLessEquals(3 * columnWidth),
    );
    expect(
      tester.getTopLeft(cellOf(1)).dy,
      lessThan(tester.getTopLeft(cellOf(5)).dy),
    );
  });

  testWidgets('tapping a cell calls onSelect with its date', (tester) async {
    await pump(tester);
    await tester.tap(cellOf(20));
    expect(tapped, [LocalDate(2026, 10, 20)]);
  });

  testWidgets('no overflow at 360 dp', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(cellOf(1)).height, GardenDayCell.height);
  });
}
