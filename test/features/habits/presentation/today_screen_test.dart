import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/habit_detail_screen.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/habits/presentation/widgets/check_toggle.dart';
import 'package:habloom/features/habits/presentation/widgets/daily_progress_card.dart';
import 'package:habloom/features/habits/presentation/widgets/day_complete_celebration.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_card.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_section.dart';

import '../../../helpers/check_in_fixtures.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/habit_detail.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/haptics.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/scrolling.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  final monWedFri = Schedule.fromWeekdays(const {1, 3, 5});
  // Thursday 2026-10-15 is the default test date; these pin other days.
  final tuesday = DateTime(2026, 10, 13, 9);
  final wednesday = DateTime(2026, 10, 14, 9);

  setUp(() => db = createTestDatabase());

  /// Seeds through [tester.runAsync]: Drift writes need real async.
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

  List<String> cardNames(WidgetTester tester) => [
    for (final card in tester.widgetList<HabitCard>(find.byType(HabitCard)))
      card.habit.name,
  ];

  Finder cardOf(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(HabitCard));

  Finder toggleOf(String name) =>
      find.descendant(of: cardOf(name), matching: find.byType(CheckToggle));

  bool isChecked(WidgetTester tester, String name) =>
      tester.widget<CheckToggle>(toggleOf(name)).checked;

  Finder inCard(String name, String text) =>
      find.descendant(of: cardOf(name), matching: find.text(text));

  Future<List<CheckInRow>> rawCheckIns(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.checkIns).get()))!;

  Future<void> tapToggle(WidgetTester tester, String name) async {
    await reveal(tester, toggleOf(name));
    await tester.tap(toggleOf(name));
    await settle(tester);
  }

  Finder sectionRow(String name) =>
      find.descendant(of: find.byType(HabitSection), matching: find.text(name));

  group('empty states', () {
    testWidgets('no habits shows "Nenhum hábito ainda" and "Criar hábito"', (
      tester,
    ) async {
      await pumpHabloomApp(tester, database: db);

      expect(find.text('Nenhum hábito ainda'), findsOneWidget);
      expect(
        find.text(
          'Comece pequeno: crie seu primeiro hábito e veja ele crescer.',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Criar hábito'), findsOneWidget);
      expect(find.text('Seus hábitos'), findsNothing);
    });

    testWidgets('active habits but none today shows "Dia livre"', (
      tester,
    ) async {
      await seed(tester, 'Correr', schedule: monWedFri);
      await pumpHabloomApp(tester, database: db, now: tuesday);

      expect(find.text('Dia livre'), findsOneWidget);
      expect(find.text('Nenhum hábito programado para hoje.'), findsOneWidget);
      expect(find.text('Nenhum hábito ainda'), findsNothing);
      expect(find.byType(HabitCard), findsNothing);
      expect(find.text('Outros dias (1)'), findsOneWidget);
    });
  });

  group('Seus hábitos', () {
    testWidgets('lists habits scheduled today in order, with icon tiles', (
      tester,
    ) async {
      await seed(tester, 'Beber água', icon: HabitIcon.water);
      await seed(tester, 'Ler 10 páginas', icon: HabitIcon.reading);
      await seed(tester, 'Meditar', icon: HabitIcon.meditation);
      await pumpHabloomApp(tester, database: db);

      expect(find.text('Seus hábitos'), findsOneWidget);
      expect(cardNames(tester), ['Beber água', 'Ler 10 páginas', 'Meditar']);
      final firstCard = find.byType(HabitCard).first;
      expect(
        find.descendant(
          of: firstCard,
          matching: find.byIcon(HabitIcon.water.iconData),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: firstCard, matching: find.byType(HabitIconTile)),
        findsOneWidget,
      );
      expect(find.text('Nenhum hábito ainda'), findsNothing);
    });

    testWidgets('a Mon/Wed/Fri habit is not listed on Tuesday', (tester) async {
      await seed(tester, 'Correr', schedule: monWedFri);
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db, now: tuesday);
      expect(cardNames(tester), ['Ler']);
    });

    testWidgets('a Mon/Wed/Fri habit is listed on Wednesday', (tester) async {
      await seed(tester, 'Correr', schedule: monWedFri);
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db, now: wednesday);
      expect(cardNames(tester), ['Correr', 'Ler']);
    });

    testWidgets('shows the footer line', (tester) async {
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db);
      await tester.scrollUntilVisible(
        find.text('1% melhor por dia = 37× melhor em um ano.'),
        100,
      );
      expect(
        find.text('1% melhor por dia = 37× melhor em um ano.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('the + button is labelled "Adicionar novo hábito"', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpHabloomApp(tester, database: db);

    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.bySemanticsLabel('Adicionar novo hábito'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('shows no spinner on the first frame', (tester) async {
    await seed(tester, 'Ler');
    await pumpHabloomApp(tester, database: db);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  group('Outros dias and Arquivados', () {
    Future<void> seedSections(WidgetTester tester) async {
      await seed(tester, 'Ler');
      await seed(tester, 'Correr', schedule: monWedFri);
      await seed(tester, 'Nadar', schedule: monWedFri);
      await seed(tester, 'Violão', icon: HabitIcon.music, archived: true);
    }

    testWidgets('headers show the counts and rows start collapsed', (
      tester,
    ) async {
      await seedSections(tester);
      await pumpHabloomApp(tester, database: db, now: tuesday);

      expect(find.text('Outros dias (2)'), findsOneWidget);
      expect(find.text('Arquivados (1)'), findsOneWidget);
      expect(sectionRow('Correr'), findsNothing);
      expect(sectionRow('Violão'), findsNothing);
    });

    testWidgets('tapping a header expands it, tapping again collapses it', (
      tester,
    ) async {
      await seedSections(tester);
      await pumpHabloomApp(tester, database: db, now: tuesday);

      await tester.tap(find.text('Outros dias (2)'));
      await tester.pumpAndSettle();
      expect(sectionRow('Correr'), findsOneWidget);
      expect(sectionRow('Nadar'), findsOneWidget);
      expect(find.text('Seg, Qua, Sex'), findsNWidgets(2));

      await tester.tap(find.text('Outros dias (2)'));
      await tester.pumpAndSettle();
      expect(sectionRow('Correr'), findsNothing);
    });

    testWidgets('archived rows use the muted tile', (tester) async {
      await seedSections(tester);
      await pumpHabloomApp(tester, database: db, now: tuesday);

      await tester.scrollUntilVisible(find.text('Arquivados (1)'), 100);
      await tester.tap(find.text('Arquivados (1)'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(sectionRow('Violão'), 100);
      expect(sectionRow('Violão'), findsOneWidget);
      final tile = tester.widget<HabitIconTile>(
        find.descendant(
          of: find.byType(HabitSection),
          matching: find.byType(HabitIconTile),
        ),
      );
      expect(tile.muted, isTrue);
      expect(tile.icon, HabitIcon.music);
    });

    testWidgets('sections are absent when empty', (tester) async {
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db);
      expect(find.byType(HabitSection), findsNothing);
      expect(find.textContaining('Outros dias'), findsNothing);
      expect(find.textContaining('Arquivados'), findsNothing);
    });

    testWidgets('"Arquivados" still shows under "Nenhum hábito ainda"', (
      tester,
    ) async {
      await seed(tester, 'Violão', archived: true);
      await pumpHabloomApp(tester, database: db);
      expect(find.text('Nenhum hábito ainda'), findsOneWidget);
      expect(find.text('Arquivados (1)'), findsOneWidget);
      expect(find.textContaining('Outros dias'), findsNothing);
    });
  });

  testWidgets('at midnight Today shows the new date and its habits', (
    tester,
  ) async {
    await seed(
      tester,
      'Quinta só',
      schedule: Schedule.fromWeekdays(const {DateTime.thursday}),
    );
    await seed(
      tester,
      'Sexta só',
      schedule: Schedule.fromWeekdays(const {DateTime.friday}),
    );
    final clock = FakeClock(DateTime(2026, 10, 15, 23, 59));
    await pumpHabloomApp(tester, database: db, clock: clock);
    expect(find.text('Quinta, 15 de outubro'), findsOneWidget);
    expect(cardNames(tester), ['Quinta só']);

    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    await settle(tester);

    expect(find.text('Sexta, 16 de outubro'), findsOneWidget);
    expect(cardNames(tester), ['Sexta só']);
    expect(find.text('Outros dias (1)'), findsOneWidget);
  });

  group('check-in', () {
    final thursday = LocalDate(2026, 10, 15);

    testWidgets('AC1: tapping the circle checks the habit', (tester) async {
      final semantics = tester.ensureSemantics();
      await seed(tester, 'Ler');
      await seed(tester, 'Correr');
      await pumpHabloomApp(tester, database: db);
      expect(isChecked(tester, 'Ler'), isFalse);
      expect(inCard('Ler', 'Comece hoje sua sequência'), findsOneWidget);

      await tapToggle(tester, 'Ler');

      expect(isChecked(tester, 'Ler'), isTrue);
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
      expect(inCard('Ler', '1 dia seguido'), findsOneWidget);
      expect(inCard('Correr', 'Comece hoje sua sequência'), findsOneWidget);
      final rows = await rawCheckIns(tester);
      expect(rows, hasLength(1));
      expect(rows.single.date, thursday);
      expect(rows.single.deletedAt, isNull);
      semantics.dispose();
    });

    testWidgets('AC2: tapping again un-checks; a third tap restores', (
      tester,
    ) async {
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db);

      await tapToggle(tester, 'Ler');
      await tapToggle(tester, 'Ler');
      expect(isChecked(tester, 'Ler'), isFalse);
      expect(inCard('Ler', 'Comece hoje sua sequência'), findsOneWidget);
      expect((await rawCheckIns(tester)).single.deletedAt, isNotNull);

      await tapToggle(tester, 'Ler');
      expect(isChecked(tester, 'Ler'), isTrue);
      expect(inCard('Ler', '1 dia seguido'), findsOneWidget);
      final rows = await rawCheckIns(tester);
      expect(rows, hasLength(1));
      expect(rows.single.deletedAt, isNull);
    });

    testWidgets('AC3: other-day and archived habits have no toggle', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await seed(tester, 'Ler');
      await seed(tester, 'Correr', schedule: monWedFri);
      await seed(tester, 'Violão', archived: true);
      await pumpHabloomApp(tester, database: db);
      await tester.tap(find.text('Outros dias (1)'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Arquivados (1)'), 100);
      await tester.tap(find.text('Arquivados (1)'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(sectionRow('Violão'), 100);

      expect(sectionRow('Correr'), findsOneWidget);
      expect(sectionRow('Violão'), findsOneWidget);
      expect(find.byType(CheckToggle, skipOffstage: false), findsOneWidget);
      expect(toggleOf('Ler'), findsOneWidget);
      expect(find.bySemanticsLabel('Marcar como feito: Correr'), findsNothing);
      expect(find.bySemanticsLabel('Marcar como feito: Violão'), findsNothing);
      semantics.dispose();
    });

    testWidgets('the hint is shown next to "Seus hábitos"', (tester) async {
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db);
      expect(find.text('Seus hábitos'), findsOneWidget);
      expect(find.text('Toque no círculo para marcar'), findsOneWidget);
    });

    testWidgets('the progress card sits above "Seus hábitos" and updates', (
      tester,
    ) async {
      await seed(tester, 'Ler');
      await seed(tester, 'Correr');
      await pumpHabloomApp(tester, database: db);
      expect(find.byType(DailyProgressCard), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(DailyProgressCard)).dy,
        lessThan(tester.getTopLeft(find.text('Seus hábitos')).dy),
      );
      expect(find.text('0/2'), findsOneWidget);
      expect(find.text('Um novo dia para crescer'), findsOneWidget);

      await tapToggle(tester, 'Ler');
      expect(find.text('1/2'), findsOneWidget);
      expect(find.text('Você está quase lá'), findsOneWidget);
      expect(find.text('Falta 1 hábito para completar o dia.'), findsOneWidget);
    });

    testWidgets('AC6: no progress card without habits today', (tester) async {
      await pumpHabloomApp(tester, database: db);
      expect(find.text('Nenhum hábito ainda'), findsOneWidget);
      expect(find.byType(DailyProgressCard), findsNothing);
    });

    testWidgets('AC6: no progress card on a free day', (tester) async {
      await seed(tester, 'Correr', schedule: monWedFri);
      await pumpHabloomApp(tester, database: db);
      expect(find.text('Dia livre'), findsOneWidget);
      expect(find.byType(DailyProgressCard), findsNothing);
    });

    testWidgets('tapping the circle does not open the habit', (tester) async {
      await seed(tester, 'Ler');
      await pumpHabloomApp(tester, database: db);
      await tapToggle(tester, 'Ler');
      expect(find.text('Editar hábito'), findsNothing);
      expect(find.byType(HabitDetailScreen), findsNothing);
      expect(find.byType(HabitCard), findsOneWidget);
      expect(isChecked(tester, 'Ler'), isTrue);
    });
  });

  group('spec 003 AC1: opening the detail', () {
    String? openedId(WidgetTester tester) => tester
        .widgetList<HabitDetailScreen>(find.byType(HabitDetailScreen))
        .singleOrNull
        ?.habitId;

    testWidgets('tapping the card name opens its detail', (tester) async {
      await seed(tester, 'Ler');
      await seed(tester, 'Correr');
      await pumpHabloomApp(tester, database: db);
      final ler = tester.widget<HabitCard>(cardOf('Ler')).habit.id;
      await openDetail(tester, 'Ler');
      expect(openedId(tester), ler);
      expect(find.text('Editar hábito'), findsNothing);
    });

    testWidgets('"Outros dias" and "Arquivados" rows open the detail', (
      tester,
    ) async {
      await seed(tester, 'Correr', schedule: monWedFri);
      await seed(tester, 'Violão', archived: true);
      await pumpHabloomApp(tester, database: db);

      Finder row(String name) => find.descendant(
        of: find.byType(HabitSection),
        matching: find.text(name),
      );

      await revealAndTap(tester, find.text('Outros dias (1)'));
      await revealAndTap(tester, row('Correr'));
      await settle(tester);
      expect(find.byType(HabitDetailScreen), findsOneWidget);
      expect(find.text('Seg, Qua, Sex'), findsOneWidget);
      await tapBack(tester);

      await revealAndTap(tester, find.text('Arquivados (1)'));
      await revealAndTap(tester, row('Violão'));
      await settle(tester);
      expect(find.byType(HabitDetailScreen), findsOneWidget);
      expect(find.text('Arquivado'), findsOneWidget);
    });
  });

  group('AC18: day-complete celebration', () {
    final thursday = LocalDate(2026, 10, 15);

    setUp(() => DailyProgressCard.debugCelebrationCount = 0);

    /// Seeds A, B and C, with A and B checked today.
    Future<void> seedTwoOfThree(WidgetTester tester) =>
        tester.runAsync(() async {
          final a = await seedHabit(db, name: 'A');
          final b = await seedHabit(db, name: 'B');
          await seedHabit(db, name: 'C');
          await seedCheckIns(db, a, [thursday]);
          await seedCheckIns(db, b, [thursday]);
        });

    /// Taps [name]'s circle and lets the write reach the screen, without
    /// running animations to the end.
    Future<void> tapAndPump(WidgetTester tester, String name) async {
      await reveal(tester, toggleOf(name));
      await tester.tap(toggleOf(name));
      // The write and the provider chain need a few real event-loop turns.
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    testWidgets('plays once when the last habit is checked', (tester) async {
      await seedTwoOfThree(tester);
      await pumpHabloomApp(tester, database: db);
      expect(find.text('2/3'), findsOneWidget);
      expect(find.byType(DayCompleteCelebration), findsNothing);

      await tapAndPump(tester, 'C');
      expect(find.text('3/3'), findsOneWidget);
      expect(find.byType(DayCompleteCelebration), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(DayCompleteCelebration), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(DayCompleteCelebration), findsNothing);
      expect(DailyProgressCard.debugCelebrationCount, 1);
    });

    testWidgets('unchecking and checking again replays it', (tester) async {
      await seedTwoOfThree(tester);
      await pumpHabloomApp(tester, database: db);

      await tapAndPump(tester, 'C');
      await tester.pumpAndSettle();
      await tapAndPump(tester, 'C');
      await tester.pumpAndSettle();
      expect(find.text('2/3'), findsOneWidget);

      await tapAndPump(tester, 'C');
      expect(find.byType(DayCompleteCelebration), findsOneWidget);
      await tester.pumpAndSettle();
      expect(DailyProgressCard.debugCelebrationCount, 2);
    });

    testWidgets('does not play when Today opens on a complete day', (
      tester,
    ) async {
      await tester.runAsync(() async {
        for (final name in ['A', 'B', 'C']) {
          final habit = await seedHabit(db, name: name);
          await seedCheckIns(db, habit, [thursday]);
        }
      });
      await pumpHabloomApp(tester, database: db);
      expect(find.text('3/3'), findsOneWidget);
      expect(find.byType(DayCompleteCelebration), findsNothing);
      expect(DailyProgressCard.debugCelebrationCount, 0);
    });

    testWidgets('with animations disabled: no celebration, haptic kept', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final haptics = recordHaptics(tester);
      await seedTwoOfThree(tester);
      await pumpHabloomApp(tester, database: db);

      await tapAndPump(tester, 'C');
      expect(find.text('3/3'), findsOneWidget);
      expect(find.byType(DayCompleteCelebration), findsNothing);
      await tester.pumpAndSettle();
      expect(DailyProgressCard.debugCelebrationCount, 0);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });
  });

  group('AC14: at-risk notice', () {
    final thursday = LocalDate(2026, 10, 15);

    testWidgets('1 miss left: "faça hoje para não perder seus 2 dias"', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final ler = await seedHabit(db, name: 'Ler');
        await seedCheckIns(db, ler, [
          thursday.minusDays(3),
          thursday.minusDays(2),
        ]);
      });
      await pumpHabloomApp(tester, database: db);

      const notice =
          'Sequência em risco: faça hoje para não perder seus 2 dias.';
      expect(inCard('Ler', notice), findsOneWidget);
      expect(inCard('Ler', '2 dias seguidos'), findsOneWidget);

      await tapToggle(tester, 'Ler');
      expect(find.text(notice), findsNothing);
      expect(inCard('Ler', '3 dias seguidos'), findsOneWidget);
    });

    testWidgets('2 misses left after 21 days: the "proteger" variant', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final ler = await seedHabit(
          db,
          name: 'Ler',
          startDate: thursday.minusDays(22),
        );
        await seedCheckIns(db, ler, [
          for (var back = 22; back >= 2; back--) thursday.minusDays(back),
        ]);
      });
      await pumpHabloomApp(tester, database: db);

      expect(
        inCard(
          'Ler',
          'Sequência em risco: você perdeu o último dia. '
              'Faça hoje para proteger seus 21 dias.',
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('AC4: past midnight the check-in applies to the new day', (
    tester,
  ) async {
    final thursday = LocalDate(2026, 10, 15);
    await tester.runAsync(() async {
      final ler = await seedHabit(db, name: 'Ler');
      await seedCheckIns(db, ler, [thursday]);
    });
    final clock = FakeClock(DateTime(2026, 10, 15, 23, 59));
    await pumpHabloomApp(tester, database: db, clock: clock);
    expect(isChecked(tester, 'Ler'), isTrue);
    expect(find.text('1/1'), findsOneWidget);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(minutes: 2));
    await settle(tester);

    expect(find.text('Sexta, 16 de outubro'), findsOneWidget);
    expect(isChecked(tester, 'Ler'), isFalse);
    expect(find.text('0/1'), findsOneWidget);
    var rows = await rawCheckIns(tester);
    expect(rows.single.date, thursday);
    expect(rows.single.deletedAt, isNull);

    await tapToggle(tester, 'Ler');
    expect(isChecked(tester, 'Ler'), isTrue);
    rows = await rawCheckIns(tester);
    expect([
      for (final r in rows.where((r) => r.deletedAt == null)) r.date,
    ], unorderedEquals([thursday, thursday.plusDays(1)]));
  });

  group('en-US', () {
    const english = Locale('en', 'US');

    testWidgets('empty Today shows en-US copy', (tester) async {
      await pumpHabloomApp(tester, database: db, deviceLocale: english);

      expect(find.text('Good morning'), findsOneWidget);
      expect(find.text('Thursday, October 15'), findsOneWidget);
      expect(find.text('No habits yet'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Create habit'), findsOneWidget);
    });

    testWidgets('check-in copy in en-US', (tester) async {
      final semantics = tester.ensureSemantics();
      await seed(tester, 'Read');
      await seed(tester, 'Walk');
      await pumpHabloomApp(tester, database: db, deviceLocale: english);

      expect(find.text('Your habits'), findsOneWidget);
      expect(find.text('Tap the circle to check off'), findsOneWidget);
      expect(find.text('A new day to grow'), findsOneWidget);
      expect(find.text('2 habits left to complete the day.'), findsOneWidget);
      expect(inCard('Read', 'Start your streak today'), findsOneWidget);
      expect(find.bySemanticsLabel('Mark as done: Read'), findsOneWidget);
      expect(
        find.bySemanticsLabel("Today's progress: 0 of 2 habits done"),
        findsOneWidget,
      );

      await tapToggle(tester, 'Read');
      expect(inCard('Read', '1 day in a row'), findsOneWidget);
      expect(find.bySemanticsLabel('Unmark: Read'), findsOneWidget);
      expect(find.text("You're almost there"), findsOneWidget);
      expect(find.text('1 habit left to complete the day.'), findsOneWidget);

      await tapToggle(tester, 'Walk');
      expect(
        find.text('Day complete! You got 1% better today.'),
        findsOneWidget,
      );
      expect(
        find.text('Every complete day makes your garden grow.'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('Today with habits shows en-US copy', (tester) async {
      await seed(tester, 'Read');
      await seed(tester, 'Run', schedule: monWedFri);
      await pumpHabloomApp(tester, database: db, deviceLocale: english);

      expect(find.text('Your habits'), findsOneWidget);
      expect(find.text('Other days (1)'), findsOneWidget);
      await tester.tap(find.text('Other days (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Mon, Wed, Fri'), findsOneWidget);
    });
  });
}
