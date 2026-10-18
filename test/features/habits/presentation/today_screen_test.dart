import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_card.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_section.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/pump_app.dart';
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

  group('en-US', () {
    const english = Locale('en', 'US');

    testWidgets('empty Today shows en-US copy', (tester) async {
      await pumpHabloomApp(tester, database: db, deviceLocale: english);

      expect(find.text('Good morning'), findsOneWidget);
      expect(find.text('Thursday, October 15'), findsOneWidget);
      expect(find.text('No habits yet'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Create habit'), findsOneWidget);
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
