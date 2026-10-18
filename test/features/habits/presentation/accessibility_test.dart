import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = createTestDatabase());

  final pt = lookupAppLocalizations(const Locale('pt'));

  Future<void> seed(
    WidgetTester tester,
    String name, {
    Schedule schedule = const DailySchedule(),
    bool archived = false,
  }) => tester.runAsync(
    () => seedHabit(db, name: name, schedule: schedule, archived: archived),
  );

  Future<void> openNewHabit(WidgetTester tester) async {
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
  }

  Future<void> scrollFormTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      100,
      scrollable: find
          .descendant(
            of: find.byType(HabitFormScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Today meets the tap target and label guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await seed(tester, 'Ler');
    await seed(tester, 'Correr');
    await seed(
      tester,
      'Nadar',
      schedule: Schedule.fromWeekdays(const {DateTime.monday}),
    );
    await seed(tester, 'Violão', archived: true);
    await pumpHabloomApp(tester, database: db);
    await tester.tap(find.text('Outros dias (1)'));
    await tester.tap(find.text('Arquivados (1)'));
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('the empty Today meets the guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpHabloomApp(tester, database: db);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('the habit form meets the guidelines, top and bottom', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpHabloomApp(tester, database: db);
    await openNewHabit(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await scrollFormTo(tester, find.bySemanticsLabel('Domingo'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('every icon button is named and shows its selected state', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpHabloomApp(tester, database: db);
    await openNewHabit(tester);

    for (final icon in HabitIcon.values) {
      final finder = find.bySemanticsLabel(icon.label(pt));
      await scrollFormTo(tester, finder);
      expect(
        tester.getSemantics(finder),
        isSemantics(
          label: icon.label(pt),
          isButton: true,
          isSelected: icon == HabitIcon.defaultIcon,
          hasTapAction: true,
        ),
        reason: icon.key,
      );
    }
    semantics.dispose();
  });

  testWidgets('weekday buttons are named "Segunda" to "Domingo"', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpHabloomApp(tester, database: db);
    await openNewHabit(tester);

    for (final day in [
      'Segunda',
      'Terça',
      'Quarta',
      'Quinta',
      'Sexta',
      'Sábado',
      'Domingo',
    ]) {
      final finder = find.bySemanticsLabel(day);
      await scrollFormTo(tester, finder);
      expect(
        tester.getSemantics(finder),
        isSemantics(
          label: day,
          isButton: true,
          // Daily mode: every day shows as selected.
          isSelected: true,
          hasTapAction: true,
        ),
        reason: day,
      );
    }
    semantics.dispose();
  });

  testWidgets('the close button is "Fechar"', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpHabloomApp(tester, database: db);
    await openNewHabit(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Fechar')),
      isSemantics(label: 'Fechar', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });
}
