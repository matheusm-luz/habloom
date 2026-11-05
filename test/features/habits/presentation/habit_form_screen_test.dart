import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/habit_form_first_run.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_card.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_section.dart';
import 'package:habloom/features/habits/presentation/widgets/reminder_field.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';

import '../../../helpers/fake_reminders.dart';
import '../../../helpers/habit_detail.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  // A tap that misses its widget (e.g. under the pinned save bar) must fail.
  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

  setUp(() => db = createTestDatabase());

  Future<void> seed(
    WidgetTester tester,
    String name, {
    Schedule schedule = const DailySchedule(),
    HabitIcon icon = HabitIcon.defaultIcon,
    bool archived = false,
  }) => tester.runAsync(
    () => seedHabit(
      db,
      name: name,
      schedule: schedule,
      icon: icon,
      archived: archived,
    ),
  );

  Future<List<HabitRow>> rows(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.habits).get()))!;

  List<String> cardNames(WidgetTester tester) => [
    for (final card in tester.widgetList<HabitCard>(find.byType(HabitCard)))
      card.habit.name,
  ];

  Finder primaryButton(String label) =>
      find.widgetWithText(FilledButton, label);

  bool isEnabled(WidgetTester tester, Finder button) =>
      tester.widget<FilledButton>(button).onPressed != null;

  Finder nameField() => find.byType(TextField);

  /// Scrolls the form until [finder] is built and fully visible.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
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
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  /// Scrolls to [finder] and taps it.
  Future<void> tapInForm(WidgetTester tester, Finder finder) async {
    await scrollTo(tester, finder);
    await tester.tap(finder);
    await tester.pump();
  }

  Future<void> openNewFromFab(WidgetTester tester) async {
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
  }

  /// Taps "Criar hábito"/"Salvar" and waits for the DB write and the pop.
  Future<void> submit(WidgetTester tester, String label) async {
    await tester.tap(primaryButton(label));
    await settle(tester);
  }

  group('New habit', () {
    testWidgets('"Criar hábito" on the empty state opens "Novo hábito" over '
        'the bottom bar', (tester) async {
      await pumpHabloomApp(tester, database: db);
      await tester.tap(primaryButton('Criar hábito'));
      await tester.pumpAndSettle();

      expect(find.byType(HabitFormScreen), findsOneWidget);
      expect(find.text('Novo hábito'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('the + button opens "Novo hábito"', (tester) async {
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db);
      await openNewFromFab(tester);
      expect(find.text('Novo hábito'), findsOneWidget);
    });

    testWidgets('a fresh form has the button disabled and no name error', (
      tester,
    ) async {
      await pumpHabloomApp(tester, database: db);
      await openNewFromFab(tester);

      expect(isEnabled(tester, primaryButton('Criar hábito')), isFalse);
      expect(find.text('Dê um nome ao seu hábito.'), findsNothing);
    });

    testWidgets('a name of only spaces keeps the button disabled', (
      tester,
    ) async {
      await pumpHabloomApp(tester, database: db);
      await openNewFromFab(tester);
      await tester.enterText(nameField(), '   ');
      await tester.pump();

      expect(isEnabled(tester, primaryButton('Criar hábito')), isFalse);
    });

    testWidgets('editing the name to blank shows the name error', (
      tester,
    ) async {
      await pumpHabloomApp(tester, database: db);
      await openNewFromFab(tester);
      await tester.enterText(nameField(), 'Ler');
      await tester.pump();
      expect(isEnabled(tester, primaryButton('Criar hábito')), isTrue);

      await tester.enterText(nameField(), '');
      await tester.pump();
      expect(find.text('Dê um nome ao seu hábito.'), findsOneWidget);
      expect(isEnabled(tester, primaryButton('Criar hábito')), isFalse);
    });

    testWidgets('"  Ler  " is saved trimmed', (tester) async {
      await pumpHabloomApp(tester, database: db);
      await openNewFromFab(tester);
      await tester.enterText(nameField(), '  Ler  ');
      await tester.pump();
      await submit(tester, 'Criar hábito');

      expect((await rows(tester)).single.name, 'Ler');
    });

    testWidgets('the name stops at 60 characters', (tester) async {
      await pumpHabloomApp(tester, database: db);
      await openNewFromFab(tester);
      await tester.enterText(nameField(), 'a' * 70);
      await tester.pump();

      final field = tester.widget<TextField>(nameField());
      expect(field.controller!.text, hasLength(60));
    });

    testWidgets('the counter shows from 50 characters', (tester) async {
      await pumpHabloomApp(tester, database: db);
      await openNewFromFab(tester);

      await tester.enterText(nameField(), 'a' * 49);
      await tester.pump();
      expect(find.text('49/60'), findsNothing);

      await tester.enterText(nameField(), 'a' * 50);
      await tester.pump();
      expect(find.text('50/60'), findsOneWidget);
    });

    testWidgets('"Dias específicos" with no day shows the weekdays error', (
      tester,
    ) async {
      await pumpHabloomApp(tester, database: db);
      await openNewFromFab(tester);
      await tester.enterText(nameField(), 'Ler');
      await tapInForm(tester, find.text('Dias específicos'));
      for (final day in [
        'Segunda',
        'Terça',
        'Quarta',
        'Quinta',
        'Sexta',
        'Sábado',
        'Domingo',
      ]) {
        await tapInForm(tester, find.bySemanticsLabel(day));
      }

      expect(find.text('Escolha pelo menos um dia.'), findsOneWidget);
      expect(isEnabled(tester, primaryButton('Criar hábito')), isFalse);
    });

    testWidgets('all 7 days selected saves a daily habit', (tester) async {
      await pumpHabloomApp(tester, database: db);
      await openNewFromFab(tester);
      await tester.enterText(nameField(), 'Ler');
      await tapInForm(tester, find.text('Dias específicos'));
      // Turn Monday off and on again: all 7 days, specific mode.
      await tapInForm(tester, find.bySemanticsLabel('Segunda'));
      await tapInForm(tester, find.bySemanticsLabel('Segunda'));
      await submit(tester, 'Criar hábito');

      final row = (await rows(tester)).single;
      expect(row.scheduleType, 'daily');
      expect(row.weekdaysMask, 127);
    });

    testWidgets('a new habit is added last and the form closes', (
      tester,
    ) async {
      await seed(tester, 'Beber água');
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db);
      await openNewFromFab(tester);
      await tester.enterText(nameField(), 'Meditar');
      await tapInForm(tester, find.bySemanticsLabel('Meditação'));
      await submit(tester, 'Criar hábito');

      expect(find.byType(HabitFormScreen), findsNothing);
      expect(cardNames(tester), ['Beber água', 'Ler', 'Meditar']);
      final created = (await rows(tester)).last;
      expect(created.iconKey, 'meditation');
      expect(created.startDate.toIsoString(), '2026-10-15');
    });
  });

  group('Edit habit', () {
    // Thursday 2026-10-15 is the default test date.
    final monWedFri = Schedule.fromWeekdays(const {1, 3, 5});

    Finder sectionRow(String name) => find.descendant(
      of: find.byType(HabitSection),
      matching: find.text(name),
    );

    Future<void> openSection(WidgetTester tester, String header) async {
      await tester.scrollUntilVisible(
        find.text(header),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(header));
      await tester.pumpAndSettle();
    }

    Future<void> openRow(WidgetTester tester, String name) async {
      await tester.scrollUntilVisible(
        sectionRow(name),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(sectionRow(name));
      await settle(tester);
      await tapEdit(tester);
    }

    /// Opens the card's detail, then Edit habit from there.
    Future<void> openCard(WidgetTester tester, String name) async {
      await openDetail(tester, name);
      await tapEdit(tester);
    }

    String fieldText(WidgetTester tester) =>
        tester.widget<TextField>(nameField()).controller!.text;

    testWidgets('tapping a card opens "Editar hábito" prefilled', (
      tester,
    ) async {
      await seed(tester, 'Ler', icon: HabitIcon.reading);
      await pumpHabloomApp(tester, database: db);
      await openCard(tester, 'Ler');

      expect(find.text('Editar hábito'), findsOneWidget);
      expect(fieldText(tester), 'Ler');
      expect(primaryButton('Salvar'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Leitura')),
        isSemantics(isSelected: true),
      );
      await scrollTo(tester, find.text('Arquivar hábito'));
      expect(find.text('Arquivar hábito'), findsOneWidget);
      expect(find.text('Excluir hábito'), findsOneWidget);
    });

    testWidgets('saving name, icon and frequency updates Today', (
      tester,
    ) async {
      await seed(tester, 'Ler', icon: HabitIcon.reading);
      await pumpHabloomApp(tester, database: db);
      await openCard(tester, 'Ler');

      await tester.enterText(nameField(), 'Ler 10 páginas');
      await tapInForm(tester, find.bySemanticsLabel('Estudo'));
      // Every day but Monday: still scheduled on Thursday.
      await tapInForm(tester, find.bySemanticsLabel('Segunda'));
      await submit(tester, 'Salvar');

      expect(find.byType(HabitFormScreen), findsNothing);
      await tapBack(tester);
      expect(cardNames(tester), ['Ler 10 páginas']);
      final card = tester.widget<HabitCard>(find.byType(HabitCard));
      expect(card.habit.icon, HabitIcon.study);
      final row = (await rows(tester)).single;
      expect(row.weekdaysMask, 126);
    });

    testWidgets('a frequency without today moves the habit to "Outros dias"', (
      tester,
    ) async {
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db);
      await openCard(tester, 'Ler');

      await tapInForm(tester, find.bySemanticsLabel('Quinta'));
      await submit(tester, 'Salvar');
      await tapBack(tester);

      expect(find.byType(HabitCard), findsNothing);
      expect(find.text('Dia livre'), findsOneWidget);
      expect(find.text('Outros dias (1)'), findsOneWidget);
    });

    testWidgets('an other-day row opens Edit with "Arquivar hábito"', (
      tester,
    ) async {
      await seed(tester, 'Correr', schedule: monWedFri);
      await pumpHabloomApp(tester, database: db);
      await openSection(tester, 'Outros dias (1)');
      await openRow(tester, 'Correr');

      expect(find.text('Editar hábito'), findsOneWidget);
      await scrollTo(tester, find.text('Arquivar hábito'));
      expect(find.text('Arquivar hábito'), findsOneWidget);
      expect(find.text('Restaurar hábito'), findsNothing);
    });

    testWidgets('an archived row opens Edit with "Restaurar hábito"', (
      tester,
    ) async {
      await seed(tester, 'Violão', archived: true);
      await pumpHabloomApp(tester, database: db);
      await openSection(tester, 'Arquivados (1)');
      await openRow(tester, 'Violão');

      expect(find.text('Editar hábito'), findsOneWidget);
      await scrollTo(tester, find.text('Restaurar hábito'));
      expect(find.text('Restaurar hábito'), findsOneWidget);
      expect(find.text('Arquivar hábito'), findsNothing);
    });

    group('discard guard', () {
      Future<void> openEdited(WidgetTester tester) async {
        await seed(tester, 'Ler');
        await pumpHabloomApp(tester, database: db);
        await openCard(tester, 'Ler');
        await tester.enterText(nameField(), 'Ler mais');
        await tester.pump();
      }

      Future<void> tapClose(WidgetTester tester) async {
        await tester.tap(find.bySemanticsLabel('Fechar'));
        await tester.pumpAndSettle();
      }

      testWidgets('close with changes asks; "Cancelar" stays', (tester) async {
        await openEdited(tester);
        await tapClose(tester);

        expect(find.text('Descartar alterações?'), findsOneWidget);
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        expect(find.text('Descartar alterações?'), findsNothing);
        expect(find.byType(HabitFormScreen), findsOneWidget);
        expect(fieldText(tester), 'Ler mais');
      });

      testWidgets('"Descartar" closes without saving', (tester) async {
        await openEdited(tester);
        await tapClose(tester);
        await tester.tap(find.text('Descartar'));
        await tester.pumpAndSettle();

        expect(find.byType(HabitFormScreen), findsNothing);
        await tapBack(tester);
        expect(cardNames(tester), ['Ler']);
      });

      testWidgets('system back with changes asks too', (tester) async {
        await openEdited(tester);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.text('Descartar alterações?'), findsOneWidget);
        await tester.tap(find.text('Descartar'));
        await tester.pumpAndSettle();
        expect(find.byType(HabitFormScreen), findsNothing);
      });

      testWidgets('without changes, close and back pop at once', (
        tester,
      ) async {
        await seed(tester, 'Ler');
        await pumpHabloomApp(tester, database: db);

        await openCard(tester, 'Ler');
        await tapClose(tester);
        expect(find.text('Descartar alterações?'), findsNothing);
        expect(find.byType(HabitFormScreen), findsNothing);

        await tapEdit(tester);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Descartar alterações?'), findsNothing);
        expect(find.byType(HabitFormScreen), findsNothing);
      });

      testWidgets('reverting a change closes at once', (tester) async {
        await openEdited(tester);
        await tester.enterText(nameField(), 'Ler');
        await tester.pump();
        await tapClose(tester);
        expect(find.text('Descartar alterações?'), findsNothing);
        expect(find.byType(HabitFormScreen), findsNothing);
      });
    });
  });

  group('Archive, restore, delete', () {
    /// Opens the card's detail, then Edit habit from there.
    Future<void> openCard(WidgetTester tester, String name) async {
      await openDetail(tester, name);
      await tapEdit(tester);
    }

    /// Taps an action at the end of the form and waits for the DB write.
    Future<void> formAction(WidgetTester tester, String label) async {
      await tapInForm(tester, find.text(label));
      await settle(tester);
    }

    testWidgets('archive returns to Today with an undo snackbar', (
      tester,
    ) async {
      await seed(tester, 'A');
      await seed(tester, 'B');
      await seed(tester, 'C');
      await pumpHabloomApp(tester, database: db);
      await openCard(tester, 'B');
      await formAction(tester, 'Arquivar hábito');

      expect(find.byType(HabitFormScreen), findsNothing);
      expect(cardNames(tester), ['A', 'C']);
      expect(find.text('Hábito arquivado'), findsOneWidget);
      expect(find.text('Arquivados (1)'), findsOneWidget);

      await tester.tap(find.text('Desfazer'));
      await settle(tester);
      expect(cardNames(tester), ['A', 'B', 'C']);
      expect(find.textContaining('Arquivados'), findsNothing);
    });

    group('archive notice', () {
      Finder notice() => find.byType(SnackBar);

      Finder closeButton() =>
          find.descendant(of: notice(), matching: find.byType(IconButton));

      Future<void> archiveB(WidgetTester tester) async {
        await seed(tester, 'A');
        await seed(tester, 'B');
        await pumpHabloomApp(tester, database: db);
        await openCard(tester, 'B');
        await formAction(tester, 'Arquivar hábito');
      }

      testWidgets('floats above the + button without covering it', (
        tester,
      ) async {
        await archiveB(tester);

        expect(notice(), findsOneWidget);
        final noticeRect = tester.getRect(notice());
        final fabRect = tester.getRect(find.byType(FloatingActionButton));
        expect(noticeRect.overlaps(fabRect), isFalse);
        expect(noticeRect.bottom, lessThanOrEqualTo(fabRect.top));
      });

      testWidgets('closes by itself after 3 seconds', (tester) async {
        await archiveB(tester);
        expect(find.text('Hábito arquivado'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 2900));
        expect(find.text('Hábito arquivado'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        expect(find.text('Hábito arquivado'), findsNothing);
        // Closing it keeps the habit archived.
        expect(cardNames(tester), ['A']);
      });

      testWidgets('the close button dismisses it before 3 seconds', (
        tester,
      ) async {
        await archiveB(tester);
        expect(closeButton(), findsOneWidget);

        await tester.pump(const Duration(seconds: 1));
        await tester.tap(closeButton());
        await tester.pumpAndSettle();

        expect(find.text('Hábito arquivado'), findsNothing);
        expect(cardNames(tester), ['A']);
      });

      testWidgets('with a screen reader it stays until closed', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(accessibleNavigation: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await archiveB(tester);

        await tester.pump(const Duration(seconds: 10));
        expect(find.text('Hábito arquivado'), findsOneWidget);

        await tester.tap(closeButton());
        await tester.pumpAndSettle();
        expect(find.text('Hábito arquivado'), findsNothing);
      });
    });

    testWidgets('restore from "Arquivados" keeps the start date', (
      tester,
    ) async {
      await seed(tester, 'Ler', archived: true);
      final before = (await rows(tester)).single;
      await pumpHabloomApp(tester, database: db);

      await tester.tap(find.text('Arquivados (1)'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(HabitSection),
          matching: find.text('Ler'),
        ),
      );
      await settle(tester);
      await tapEdit(tester);
      await formAction(tester, 'Restaurar hábito');

      expect(find.byType(HabitFormScreen), findsNothing);
      await tapBack(tester);
      expect(cardNames(tester), ['Ler']);
      final after = (await rows(tester)).single;
      expect(after.archivedAt, isNull);
      expect(after.startDate, before.startDate);
      expect(after.sortOrder, before.sortOrder);
    });

    testWidgets('delete asks first; "Cancelar" keeps the habit', (
      tester,
    ) async {
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db);
      await openCard(tester, 'Ler');
      await formAction(tester, 'Excluir hábito');

      expect(find.text('Excluir hábito?'), findsOneWidget);
      expect(
        find.text(
          'Esse hábito e todo o histórico dele vão sumir do app. '
          'Essa ação não pode ser desfeita.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.byType(HabitFormScreen), findsOneWidget);
      expect((await rows(tester)).single.deletedAt, isNull);
    });

    testWidgets('"Excluir" soft-deletes and removes it from Today', (
      tester,
    ) async {
      await seed(tester, 'Ler');
      await seed(tester, 'Correr');
      await pumpHabloomApp(tester, database: db);
      await openCard(tester, 'Ler');
      await formAction(tester, 'Excluir hábito');
      await tester.tap(find.text('Excluir'));
      await settle(tester);

      expect(find.byType(HabitFormScreen), findsNothing);
      expect(cardNames(tester), ['Correr']);
      expect(find.byType(HabitSection), findsNothing);
      final deleted = (await rows(tester)).firstWhere((r) => r.name == 'Ler');
      expect(deleted.deletedAt, isNotNull);
    });
  });

  group('Reminder (spec 006)', () {
    const hint =
        'As notificações estão desativadas. Sem elas, o lembrete não aparece.';
    const morning = LocalTime(7, 30);

    Finder reminderSwitch() => find.descendant(
      of: find.byType(ReminderField),
      matching: find.byType(Switch),
    );

    bool switchOn(WidgetTester tester) =>
        tester.widget<Switch>(reminderSwitch()).value;

    Future<void> openNew(
      WidgetTester tester, {
      FakeReminderScheduler? scheduler,
      FakeNotificationAccessGateway? gateway,
    }) async {
      await pumpHabloomApp(
        tester,
        database: db,
        reminderScheduler: scheduler,
        notificationAccess: gateway,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Criar hábito'));
      await tester.pumpAndSettle();
    }

    Future<String> seedWithReminder(WidgetTester tester) async =>
        (await tester.runAsync(
          () => seedHabit(db, name: 'Ler', reminderTime: morning),
        ))!.id;

    Future<void> openEdit(
      WidgetTester tester, {
      FakeReminderScheduler? scheduler,
      FakeNotificationAccessGateway? gateway,
    }) async {
      await pumpHabloomApp(
        tester,
        database: db,
        reminderScheduler: scheduler,
        notificationAccess: gateway,
      );
      await openDetail(tester, 'Ler');
      await tapEdit(tester);
    }

    Future<void> toggleReminder(WidgetTester tester) async {
      await tapInForm(tester, reminderSwitch());
      await settle(tester);
    }

    /// Picks [time] in the time picker, through its text input.
    Future<void> pickTime(
      WidgetTester tester,
      String current,
      LocalTime time,
    ) async {
      await tapInForm(tester, find.text(current));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextField),
      );
      final iso = time.toIsoString();
      await tester.enterText(fields.at(0), iso.substring(0, 2));
      await tester.enterText(fields.at(1), iso.substring(3));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    void resume(WidgetTester tester) => const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);

    testWidgets('New habit: between frequency and the shield card, off with '
        'no time; on shows 08:00 (AC1)', (tester) async {
      await openNew(tester);
      await scrollTo(tester, find.text('Lembrete'));

      double top(Finder finder) => tester.getTopLeft(finder).dy;
      expect(
        top(find.text('Lembrete')),
        greaterThan(top(find.text('Frequência'))),
      );
      expect(
        top(find.text('Lembrete')),
        lessThan(top(find.textContaining('Sua sequência começa'))),
      );
      expect(switchOn(tester), isFalse);
      expect(find.text('Sem lembrete'), findsOneWidget);
      expect(find.text('08:00'), findsNothing);

      await toggleReminder(tester);
      expect(switchOn(tester), isTrue);
      expect(find.text('08:00'), findsOneWidget);
    });

    testWidgets('07:30 is saved and Edit reopens with it (AC2)', (
      tester,
    ) async {
      await openNew(tester);
      await tester.enterText(nameField(), 'Ler');
      await toggleReminder(tester);
      await pickTime(tester, '08:00', morning);
      await scrollTo(tester, find.text('07:30'));
      expect(find.text('07:30'), findsOneWidget);
      await submit(tester, 'Criar hábito');

      expect((await rows(tester)).single.reminderTime, morning);
      await openDetail(tester, 'Ler');
      await tapEdit(tester);
      await scrollTo(tester, find.text('Lembrete'));
      expect(switchOn(tester), isTrue);
      expect(find.text('07:30'), findsOneWidget);
    });

    testWidgets('turned off and saved: no reminder, nothing pending (AC2)', (
      tester,
    ) async {
      final id = await seedWithReminder(tester);
      final scheduler = FakeReminderScheduler();
      await openEdit(tester, scheduler: scheduler);
      for (var i = 0; i < 50 && scheduler.pendingById.isEmpty; i++) {
        await settle(tester);
      }
      expect(scheduler.pendingReminders.map((r) => r.habitId), contains(id));

      await toggleReminder(tester);
      await submit(tester, 'Salvar');
      for (var i = 0; i < 50 && scheduler.pendingById.isNotEmpty; i++) {
        await settle(tester);
      }

      expect((await rows(tester)).single.reminderTime, isNull);
      expect(scheduler.pendingById, isEmpty);
    });

    testWidgets('changing only the reminder asks before discarding (AC18)', (
      tester,
    ) async {
      await seedWithReminder(tester);
      await openEdit(tester);
      await pickTime(tester, '07:30', const LocalTime(7, 45));

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Descartar alterações?'), findsOneWidget);
    });

    group('permission (AC14, AC15)', () {
      testWidgets('granted: no request and no hint', (tester) async {
        final gateway = FakeNotificationAccessGateway();
        await openNew(tester, gateway: gateway);
        await toggleReminder(tester);
        expect(gateway.requestCount, 0);
        expect(find.text(hint), findsNothing);
      });

      testWidgets('denied: asks once; still denied shows "Permitir" and the '
          'reminder saves', (tester) async {
        final gateway = FakeNotificationAccessGateway(
          state: NotificationAccess.denied,
        );
        await openNew(tester, gateway: gateway);
        await tester.enterText(nameField(), 'Ler');
        await toggleReminder(tester);

        expect(gateway.requestCount, 1);
        await scrollTo(tester, find.text(hint));
        expect(find.text('Permitir'), findsOneWidget);
        expect(switchOn(tester), isTrue);
        expect(isEnabled(tester, primaryButton('Criar hábito')), isTrue);

        await submit(tester, 'Criar hábito');
        expect(
          (await rows(tester)).single.reminderTime,
          LocalTime.defaultReminder,
        );
      });

      testWidgets('"Permitir" asks again; blocked offers the settings', (
        tester,
      ) async {
        final gateway = FakeNotificationAccessGateway(
          state: NotificationAccess.denied,
        );
        await openNew(tester, gateway: gateway);
        await toggleReminder(tester);

        gateway.requestResult = NotificationAccess.blocked;
        await tapInForm(tester, find.text('Permitir'));
        await settle(tester);
        expect(gateway.requestCount, 2);

        await tapInForm(tester, find.text('Abrir configurações'));
        await settle(tester);
        expect(gateway.openSettingsCount, 1);
      });

      testWidgets('allowed in the settings: the hint goes on resume', (
        tester,
      ) async {
        final gateway = FakeNotificationAccessGateway(
          state: NotificationAccess.blocked,
        );
        await openNew(tester, gateway: gateway);
        await toggleReminder(tester);
        await scrollTo(tester, find.text(hint));

        gateway.state = NotificationAccess.granted;
        resume(tester);
        await settle(tester);
        expect(find.text(hint), findsNothing);
      });

      testWidgets('Edit with the reminder on and blocked shows the hint '
          'without asking', (tester) async {
        await seedWithReminder(tester);
        final gateway = FakeNotificationAccessGateway(
          state: NotificationAccess.blocked,
        );
        await openEdit(tester, gateway: gateway);
        await scrollTo(tester, find.text(hint));
        expect(find.text('Abrir configurações'), findsOneWidget);
        expect(gateway.requestCount, 0);
      });
    });
  });

  group('first-run mode (spec 008)', () {
    late List<String> calls;
    const header = SizedBox(key: Key('first-run-header'), width: 8);

    Finder skipButton() => find.widgetWithText(TextButton, 'Pular por agora');

    Finder reminderSwitch() => find.descendant(
      of: find.byType(ReminderField),
      matching: find.byType(Switch),
    );

    Future<void> openFirstRun(
      WidgetTester tester, {
      FakeNotificationAccessGateway? gateway,
    }) async {
      calls = [];
      await pumpInApp(
        tester,
        HabitFormScreen(
          firstRun: HabitFormFirstRun(
            header: header,
            onSaved: () => calls.add('saved'),
            onSkip: () => calls.add('skip'),
            onBack: () => calls.add('back'),
            onPermissionRequested: () => calls.add('permission'),
          ),
        ),
        database: db,
        notificationAccess: gateway,
      );
    }

    testWidgets('title, header and "Pular por agora" in place of close', (
      tester,
    ) async {
      await openFirstRun(tester);
      expect(find.text('Seu primeiro hábito'), findsOneWidget);
      expect(find.text('Novo hábito'), findsNothing);
      expect(find.byKey(const Key('first-run-header')), findsOneWidget);
      expect(find.bySemanticsLabel('Fechar'), findsNothing);
      expect(tester.getSize(skipButton()).height, greaterThanOrEqualTo(48));

      await tester.tap(skipButton());
      expect(calls, ['skip']);
      expect(await rows(tester), isEmpty);
    });

    testWidgets('saving creates the habit today and does not pop', (
      tester,
    ) async {
      await openFirstRun(tester);
      await tester.enterText(nameField(), 'Ler');
      await tester.pump();
      await submit(tester, 'Criar hábito');

      final created = (await rows(tester)).single;
      expect(created.name, 'Ler');
      expect(created.startDate.toIsoString(), '2026-10-15');
      expect(calls, ['saved']);
      expect(find.byType(HabitFormScreen), findsOneWidget);
    });

    testWidgets('back on a clean form calls onBack', (tester) async {
      await openFirstRun(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(calls, ['back']);
      expect(find.byType(HabitFormScreen), findsOneWidget);
    });

    testWidgets('back on a dirty form asks; "Descartar" calls onBack', (
      tester,
    ) async {
      await openFirstRun(tester);
      await tester.enterText(nameField(), 'Ler');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(calls, isEmpty);

      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();
      expect(calls, ['back']);
      expect(await rows(tester), isEmpty);
    });

    testWidgets('back on a dirty form, "Cancelar" stays', (tester) async {
      await openFirstRun(tester);
      await tester.enterText(nameField(), 'Ler');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('the reminder switch while not granted tells before asking', (
      tester,
    ) async {
      final gateway = FakeNotificationAccessGateway(
        state: NotificationAccess.denied,
      );
      await openFirstRun(tester, gateway: gateway);
      await tapInForm(tester, reminderSwitch());
      await settle(tester);
      expect(calls, ['permission']);
      expect(gateway.requestCount, 1);

      await tapInForm(tester, find.text('Permitir'));
      await settle(tester);
      expect(calls, ['permission', 'permission']);
      expect(gateway.requestCount, 2);
    });

    testWidgets('the reminder switch while granted asks nothing', (
      tester,
    ) async {
      final gateway = FakeNotificationAccessGateway();
      await openFirstRun(tester, gateway: gateway);
      await tapInForm(tester, reminderSwitch());
      await settle(tester);
      expect(calls, isEmpty);
      expect(gateway.requestCount, 0);
    });
  });

  testWidgets('en-US: the form shows en-US copy and labels', (tester) async {
    await pumpHabloomApp(
      tester,
      database: db,
      deviceLocale: const Locale('en', 'US'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create habit'));
    await tester.pumpAndSettle();

    expect(find.text('New habit'), findsOneWidget);
    expect(find.text('What habit do you want to build?'), findsOneWidget);
    expect(primaryButton('Create habit'), findsOneWidget);
    expect(find.bySemanticsLabel('Walking'), findsOneWidget);
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
    await scrollTo(tester, find.bySemanticsLabel('Monday'));
    expect(find.bySemanticsLabel('Monday'), findsOneWidget);
    expect(find.text('Every day'), findsOneWidget);
    expect(find.text('Specific days'), findsOneWidget);
  });

  testWidgets('en-US: the reminder row and its hint (spec 006)', (
    tester,
  ) async {
    final gateway = FakeNotificationAccessGateway(
      state: NotificationAccess.denied,
    );
    await pumpHabloomApp(
      tester,
      database: db,
      deviceLocale: const Locale('en', 'US'),
      notificationAccess: gateway,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create habit'));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Reminder'));
    expect(find.text('No reminder'), findsOneWidget);
    await tapInForm(
      tester,
      find.descendant(
        of: find.byType(ReminderField),
        matching: find.byType(Switch),
      ),
    );
    await settle(tester);
    expect(find.text("On the habit's scheduled days."), findsOneWidget);
    await scrollTo(tester, find.text('Allow'));
    expect(
      find.text(
        "Notifications are off. Without them, the reminder won't show.",
      ),
      findsOneWidget,
    );

    gateway.requestResult = NotificationAccess.blocked;
    await tapInForm(tester, find.text('Allow'));
    await settle(tester);
    await scrollTo(tester, find.text('Open settings'));
    expect(find.text('Open settings'), findsOneWidget);
  });
}
