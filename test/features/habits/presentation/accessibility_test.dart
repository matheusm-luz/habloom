import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/widgets/flame_icon.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/habits/presentation/widgets/check_toggle.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_card.dart';
import 'package:habloom/features/habits/presentation/widgets/reminder_field.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/fake_reminders.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/scrolling.dart';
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
    // The progress card pushes the sections below the fold.
    await revealAndTap(tester, find.text('Outros dias (1)'));
    await revealAndTap(tester, find.text('Arquivados (1)'));

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  group('check-ins on Today', () {
    final thursday = LocalDate(2026, 10, 15);

    /// "Ler" checked today, "Correr" unchecked and at risk (done on the two
    /// days before yesterday), "Meditar" unchecked with no streak.
    Future<void> seedBoard(WidgetTester tester) => tester.runAsync(() async {
      final ler = await seedHabit(db, name: 'Ler');
      final correr = await seedHabit(db, name: 'Correr');
      await seedHabit(db, name: 'Meditar');
      await seedCheckIns(db, ler, [thursday]);
      await seedCheckIns(db, correr, [
        thursday.minusDays(3),
        thursday.minusDays(2),
      ]);
    });

    Finder toggleOf(String name) => find.descendant(
      of: find.ancestor(of: find.text(name), matching: find.byType(HabitCard)),
      matching: find.byType(CheckToggle),
    );

    testWidgets('meets the tap target, label and contrast guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await seedBoard(tester);
      await pumpHabloomApp(tester, database: db);
      expect(
        find.textContaining('Sequência em risco', skipOffstage: false),
        findsOneWidget,
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await reveal(tester, find.text('Meditar'));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('the toggle announces its state before and after a tap', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await seedBoard(tester);
      await pumpHabloomApp(tester, database: db);

      expect(
        tester.getSemantics(toggleOf('Ler')),
        matchesSemantics(
          label: 'Desmarcar: Ler',
          isButton: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(toggleOf('Correr')),
        matchesSemantics(
          label: 'Marcar como feito: Correr',
          isButton: true,
          hasCheckedState: true,
          hasTapAction: true,
        ),
      );

      await reveal(tester, toggleOf('Correr'));
      await tester.tap(toggleOf('Correr'));
      await settle(tester);
      expect(
        tester.getSemantics(toggleOf('Correr')),
        matchesSemantics(
          label: 'Desmarcar: Correr',
          isButton: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('the progress card is announced', (tester) async {
      final semantics = tester.ensureSemantics();
      await seedBoard(tester);
      await pumpHabloomApp(tester, database: db);
      expect(
        find.bySemanticsLabel('Progresso do dia: 1 de 3 hábitos feitos'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('the flame is not in the semantics tree', (tester) async {
      final semantics = tester.ensureSemantics();
      await seedBoard(tester);
      await pumpHabloomApp(tester, database: db);
      final flames = find.byType(FlameIcon);
      expect(flames, findsWidgets);
      expect(
        find.descendant(of: flames, matching: find.byType(ExcludeSemantics)),
        findsNWidgets(flames.evaluate().length),
      );
      // "Ler" (1 day) reads its name and streak, nothing for the flame.
      expect(
        tester.getSemantics(find.text('Ler')).getSemanticsData().label,
        'Ler\n1 dia seguido',
      );
      semantics.dispose();
    });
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

  for (final width in [412.0, 360.0]) {
    testWidgets('the reminder row with the permission hint at $width dp '
        '(spec 006, AC21)', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await pumpHabloomApp(
        tester,
        database: db,
        notificationAccess: FakeNotificationAccessGateway(
          state: NotificationAccess.denied,
        ),
      );
      await openNewHabit(tester);
      final reminderSwitch = find.descendant(
        of: find.byType(ReminderField),
        matching: find.byType(Switch),
      );
      await scrollFormTo(tester, reminderSwitch);
      await tester.tap(reminderSwitch);
      await tester.pumpAndSettle();
      await scrollFormTo(tester, find.text('Permitir'));

      expect(
        tester.getSemantics(reminderSwitch),
        isSemantics(label: 'Ativar lembrete', isToggled: true),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('Horário do lembrete, 08:00'),
        ),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('Permitir')),
        isSemantics(label: 'Permitir', isButton: true),
      );
      // Scoped to the reminder row: the whole-screen guidelines also flag
      // older parts of the form (weekday buttons at 360 dp, the shield card
      // contrast), which spec 006 does not change.
      for (final target in [
        reminderSwitch,
        find.bySemanticsLabel('Horário do lembrete, 08:00'),
        find.text('Permitir'),
      ]) {
        final size = tester.getSemantics(target).rect.size;
        expect(size.width, greaterThanOrEqualTo(48), reason: '$target');
        expect(size.height, greaterThanOrEqualTo(48), reason: '$target');
      }
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }
}
