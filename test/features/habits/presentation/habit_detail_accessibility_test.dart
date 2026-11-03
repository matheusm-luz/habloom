import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/core/widgets/flame_icon.dart';
import 'package:habloom/features/habits/presentation/widgets/detail_streak_card.dart';
import 'package:habloom/features/habits/presentation/widgets/recent_weeks_grid_card.dart';
import 'package:habloom/features/habits/presentation/widgets/shield_card.dart';
import 'package:habloom/features/habits/presentation/widgets/weekly_done_chart_card.dart';
import 'package:habloom/features/streaks/domain/shield.dart';

import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/habit_detail.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = createTestDatabase());

  // Thursday 2026-10-15 is the default test date.
  LocalDate oct(int day) => LocalDate(2026, 10, day);

  /// A daily habit since 2026-10-07 (so the first weeks of the chart are
  /// before the start), done on the 13th and 14th.
  Future<void> seedAndOpen(
    WidgetTester tester, {
    double width = 412,
    LocalTime? reminderTime,
  }) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final habit = await seedHabit(
        db,
        name: 'Ler',
        startDate: oct(7),
        reminderTime: reminderTime,
      );
      await seedCheckIns(db, habit, [oct(13), oct(14)]);
    });
    await pumpHabloomApp(tester, database: db);
    await openDetail(tester, 'Ler');
  }

  Finder cellOn(LocalDate date) => find.byWidgetPredicate(
    (w) => w is RecentWeeksGridCell && w.cell.date == date,
  );

  Finder barOf(LocalDate monday) => find.byWidgetPredicate(
    (w) => w is WeeklyDoneBar && w.week.monday == monday,
  );

  testWidgets('AC13: cells announce date and state; editable ones are '
      'buttons with a hint', (tester) async {
    final handle = tester.ensureSemantics();
    await seedAndOpen(tester);

    expect(
      tester.getSemantics(cellOn(oct(14))),
      matchesSemantics(
        label: 'Quarta, 14 de outubro: cumprido',
        hint: 'Toque para desmarcar',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(cellOn(oct(12))),
      matchesSemantics(
        label: 'Segunda, 12 de outubro: não cumprido',
        hint: 'Toque para marcar',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(cellOn(oct(15))),
      matchesSemantics(
        label: 'Quinta, 15 de outubro: pendente',
        hint: 'Toque para marcar',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(cellOn(oct(16))),
      matchesSemantics(label: 'Sexta, 16 de outubro: não programado'),
    );
    expect(
      tester.getSemantics(cellOn(oct(6))),
      matchesSemantics(label: 'Terça, 6 de outubro: não programado'),
    );
    handle.dispose();
  });

  testWidgets('AC13: editable targets are 48x48 or more at 412 dp', (
    tester,
  ) async {
    await seedAndOpen(tester);
    final editable = tester
        .widgetList<RecentWeeksGridCell>(find.byType(RecentWeeksGridCell))
        .where((c) => c.editable)
        .toList();
    // Today − 7 … today: 2026-10-08 … 2026-10-15.
    expect(editable, hasLength(8));
    for (final cell in editable) {
      final size = tester.getSize(cellOn(cell.cell.date));
      expect(size.width, greaterThanOrEqualTo(48), reason: '${cell.cell}');
      expect(size.height, greaterThanOrEqualTo(48), reason: '${cell.cell}');
    }
  });

  testWidgets('AC13: bars announce their summary or "antes do início"', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await seedAndOpen(tester);
    expect(
      tester.getSemantics(barOf(oct(12))),
      matchesSemantics(label: 'Semana de 12/10: 2 dias cumpridos'),
    );
    expect(
      tester.getSemantics(barOf(oct(5))),
      matchesSemantics(label: 'Semana de 05/10: 0 dias cumpridos'),
    );
    expect(
      tester.getSemantics(barOf(LocalDate(2026, 9, 28))),
      matchesSemantics(label: 'Semana de 28/09: antes do início'),
    );
    handle.dispose();
  });

  testWidgets('the streak card, shield tile and back button are labelled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await seedAndOpen(tester);

    expect(
      find.bySemanticsLabel('Sequência: 2 dias seguidos. Recorde: 2 dias.'),
      findsOneWidget,
    );
    final current = find.byWidgetPredicate(
      (w) => w is ShieldLevelTile && w.level == ShieldLevel.sprouting,
    );
    expect(tester.getSemantics(current).label, contains('nível atual'));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Voltar')),
      matchesSemantics(
        label: 'Voltar',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
      ),
    );
    // The flame is decorative.
    final flames = find.descendant(
      of: find.byType(DetailStreakCard),
      matching: find.byType(FlameIcon),
    );
    expect(flames, findsOneWidget);
    expect(
      find.descendant(of: flames, matching: find.byType(ExcludeSemantics)),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('the subtitle with the reminder reads as one text', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await seedAndOpen(tester, reminderTime: const LocalTime(7, 30));
    // Read with the name in the header node, the subtitle unbroken.
    expect(
      find.bySemanticsLabel(RegExp(r'\nTodos os dias · lembrete às 07:30$')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('meets the tap target, label and contrast guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await seedAndOpen(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('at 360 dp: no overflow, cell targets 48 dp tall', (
    tester,
  ) async {
    await seedAndOpen(tester, width: 360);
    expect(tester.takeException(), isNull);
    for (final cell in tester.widgetList<RecentWeeksGridCell>(
      find.byType(RecentWeeksGridCell),
    )) {
      expect(tester.getSize(cellOn(cell.cell.date)).height, 48);
    }
  });
}
