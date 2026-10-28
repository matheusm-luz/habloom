import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/presentation/widgets/weekly_done_chart_card.dart';
import 'package:habloom/features/metrics/domain/weekly_done_series.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  // Eight contiguous weeks: 2026-08-31 … 2026-10-19.
  final firstMonday = LocalDate(2026, 8, 31);
  final weekOf1210 = LocalDate(2026, 10, 12);
  // A Monday labelled "13/09", for the screen reader examples.
  final monday1309 = LocalDate(2027, 9, 13);

  List<WeekDone> series() => [
    WeekDone(monday: firstMonday, done: 0, scheduled: 0, beforeStart: true),
    for (var i = 1; i < 6; i++)
      WeekDone(monday: firstMonday.plusDays(i * 7), done: 3, scheduled: 7),
    WeekDone(monday: weekOf1210, done: 7, scheduled: 7),
    WeekDone(monday: weekOf1210.plusDays(7), done: 1, scheduled: 4),
  ];

  Finder barFor(LocalDate monday) => find.byWidgetPredicate(
    (w) => w is WeeklyDoneBar && w.week.monday == monday,
  );

  Future<void> pump(WidgetTester tester, List<WeekDone> weeks) => pumpLocalized(
    tester,
    SizedBox(width: 380, child: WeeklyDoneChartCard(weeks: weeks)),
  );

  testWidgets('title, 8 columns, values and labels', (tester) async {
    await pump(tester, series());
    expect(find.text('Dias cumpridos por semana'), findsOneWidget);
    expect(find.byType(WeeklyDoneBar), findsNWidgets(8));
    expect(find.text('3'), findsNWidgets(5));
    expect(find.text('7'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('31/08'), findsOneWidget);
    expect(find.text('12/10'), findsOneWidget);
  });

  testWidgets('bar height is done / 7 of the track', (tester) async {
    await pump(tester, series());
    for (final week in series().skip(1)) {
      final bar = find.descendant(
        of: barFor(week.monday),
        matching: find.byType(DecoratedBox),
      );
      expect(
        tester.getSize(bar).height,
        moreOrLessEquals(WeeklyDoneBar.trackHeight * week.done / 7),
        reason: '${week.monday}',
      );
    }
  });

  testWidgets('complete bars use primary, the others barSoft', (tester) async {
    await pump(tester, series());
    Color colorOf(LocalDate monday) =>
        (tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: barFor(monday),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration)
            .color!;
    expect(colorOf(weekOf1210), AppColors.primary);
    expect(colorOf(weekOf1210.plusDays(7)), AppColors.barSoft);
    expect(colorOf(firstMonday.plusDays(7)), AppColors.barSoft);
  });

  testWidgets('a week before the start has no bar and no value', (
    tester,
  ) async {
    await pump(tester, series());
    final column = barFor(firstMonday);
    expect(
      find.descendant(of: column, matching: find.byType(DecoratedBox)),
      findsNothing,
    );
    expect(find.descendant(of: column, matching: find.text('0')), findsNothing);
  });

  testWidgets('one screen reader summary per column', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, [
      WeekDone(monday: monday1309, done: 5, scheduled: 7),
      WeekDone(monday: monday1309.plusDays(7), done: 1, scheduled: 7),
      WeekDone(
        monday: monday1309.minusDays(7),
        done: 0,
        scheduled: 0,
        beforeStart: true,
      ),
    ]);
    expect(
      tester.getSemantics(barFor(monday1309)),
      matchesSemantics(label: 'Semana de 13/09: 5 dias cumpridos'),
    );
    expect(
      tester.getSemantics(barFor(monday1309.plusDays(7))),
      matchesSemantics(label: 'Semana de 20/09: 1 dia cumprido'),
    );
    expect(
      tester.getSemantics(barFor(monday1309.minusDays(7))),
      matchesSemantics(label: 'Semana de 06/09: antes do início'),
    );
    handle.dispose();
  });
}
