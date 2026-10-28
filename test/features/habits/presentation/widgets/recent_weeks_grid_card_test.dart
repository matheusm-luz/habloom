import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/presentation/widgets/recent_weeks_grid_card.dart';
import 'package:habloom/features/metrics/domain/recent_weeks_grid.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  // Thursday; the grid starts on Monday 2026-09-07.
  final today = LocalDate(2026, 10, 15);
  final first = LocalDate(2026, 9, 7);

  final done = LocalDate(2026, 10, 14); // Wednesday.
  final missed = LocalDate(2026, 10, 13); // Tuesday.
  final old = LocalDate(2026, 10, 6); // Outside the window.

  /// 42 cells: [states] by date, missed otherwise up to today, not scheduled
  /// after it.
  List<DayCell> cells(Map<LocalDate, DayCellState> states) => [
    for (var i = 0; i < 42; i++)
      DayCell(
        date: first.plusDays(i),
        state:
            states[first.plusDays(i)] ??
            (first.plusDays(i).isAfter(today)
                ? DayCellState.notScheduled
                : DayCellState.missed),
        isToday: first.plusDays(i) == today,
      ),
  ];

  final defaultCells = cells({
    done: DayCellState.done,
    today: DayCellState.pending,
    LocalDate(2026, 10, 12): DayCellState.notScheduled,
  });
  final editable = {for (var i = 0; i <= 7; i++) today.minusDays(i)}
    ..remove(LocalDate(2026, 10, 12));

  Future<List<LocalDate>> pump(
    WidgetTester tester, {
    List<DayCell>? grid,
    Set<LocalDate>? editableDates,
    double width = 412,
  }) async {
    tester.view.physicalSize = Size(width, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final toggled = <LocalDate>[];
    await pumpLocalized(
      tester,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          width: double.infinity,
          child: RecentWeeksGridCard(
            cells: grid ?? defaultCells,
            editableDates: editableDates ?? editable,
            onToggle: toggled.add,
          ),
        ),
      ),
    );
    return toggled;
  }

  Finder cellOn(LocalDate date) => find.byWidgetPredicate(
    (w) => w is RecentWeeksGridCell && w.cell.date == date,
  );

  testWidgets('title, weekday header, 42 cells and legend', (tester) async {
    await pump(tester);
    expect(find.text('Últimas 6 semanas'), findsOneWidget);
    expect(find.text('S'), findsNWidgets(3));
    expect(find.text('T'), findsOneWidget);
    expect(find.text('Q'), findsNWidgets(2));
    expect(find.text('D'), findsOneWidget);
    expect(find.byType(RecentWeeksGridCell), findsNWidgets(42));
    expect(find.text('Cumprido'), findsOneWidget);
    expect(find.text('Não cumprido'), findsOneWidget);
    expect(find.text('Não programado'), findsOneWidget);
  });

  testWidgets('cells are labelled with the date and state', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(
      tester.getSemantics(cellOn(done)),
      matchesSemantics(
        label: 'Quarta, 14 de outubro: cumprido',
        hint: 'Toque para desmarcar',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(cellOn(missed)),
      matchesSemantics(
        label: 'Terça, 13 de outubro: não cumprido',
        hint: 'Toque para marcar',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(cellOn(today)),
      matchesSemantics(
        label: 'Quinta, 15 de outubro: pendente',
        hint: 'Toque para marcar',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(cellOn(old)),
      matchesSemantics(label: 'Terça, 6 de outubro: não cumprido'),
    );
    expect(
      tester.getSemantics(cellOn(LocalDate(2026, 10, 12))),
      matchesSemantics(label: 'Segunda, 12 de outubro: não programado'),
    );
    handle.dispose();
  });

  testWidgets('only editable cells toggle', (tester) async {
    final toggled = await pump(tester);
    await tester.tap(cellOn(missed));
    await tester.tap(cellOn(old));
    await tester.tap(cellOn(LocalDate(2026, 10, 12)));
    await tester.tap(cellOn(today.plusDays(1)));
    await tester.pump();
    expect(toggled, [missed]);
  });

  testWidgets("today's cell has the 2 dp outline", (tester) async {
    await pump(tester);
    BoxBorder? borderOf(LocalDate date) =>
        (tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: cellOn(date),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration)
            .border;
    final border = borderOf(today)! as Border;
    expect(border.top.color, AppColors.textPrimary);
    expect(border.top.width, 2);
    expect(
      (borderOf(LocalDate(2026, 10, 12))! as Border).top.width,
      1,
      reason: 'not scheduled cells have a 1 dp outline',
    );
    expect(borderOf(missed), isNull);
  });

  testWidgets('at 412 dp each target is 48x48 or more and touches the next', (
    tester,
  ) async {
    await pump(tester);
    for (final date in editable) {
      final size = tester.getSize(cellOn(date));
      expect(size.width, greaterThanOrEqualTo(48), reason: '$date');
      expect(size.height, greaterThanOrEqualTo(48), reason: '$date');
    }
    final monday = LocalDate(2026, 10, 12);
    for (var i = 0; i < 6; i++) {
      final left = tester.getRect(cellOn(monday.plusDays(i)));
      final right = tester.getRect(cellOn(monday.plusDays(i + 1)));
      expect(right.left, moreOrLessEquals(left.right));
    }
    final above = tester.getRect(cellOn(monday.minusDays(7)));
    expect(tester.getRect(cellOn(monday)).top, moreOrLessEquals(above.bottom));
  });

  testWidgets('at 360 dp targets are 48 dp tall with no overflow', (
    tester,
  ) async {
    await pump(tester, width: 360);
    expect(tester.takeException(), isNull);
    for (final date in editable) {
      expect(tester.getSize(cellOn(date)).height, 48);
    }
  });
}
