import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/habit_accent_colors.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/widgets/habloom_logo.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';
import 'package:habloom/features/habits/presentation/widgets/today_header.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  group('TodayHeader', () {
    testWidgets('shows the long date and the morning greeting', (tester) async {
      await pumpInApp(
        tester,
        const TodayHeader(),
        now: DateTime(2026, 10, 15, 9),
      );

      expect(find.text('Quinta, 15 de outubro'), findsOneWidget);
      expect(find.text('Bom dia'), findsOneWidget);
    });

    testWidgets('shows the afternoon greeting from 12:00', (tester) async {
      await pumpInApp(
        tester,
        const TodayHeader(),
        now: DateTime(2026, 10, 15, 12),
      );
      expect(find.text('Boa tarde'), findsOneWidget);
    });

    testWidgets('switches to "Boa noite" when the clock passes 18:00', (
      tester,
    ) async {
      final clock = FakeClock(DateTime(2026, 10, 15, 9));
      await pumpInApp(tester, const TodayHeader(), clock: clock);
      expect(find.text('Bom dia'), findsOneWidget);

      clock.advance(const Duration(hours: 9, minutes: 1));
      await tester.pump(const Duration(hours: 9, minutes: 1));
      await tester.pump();

      expect(find.text('Boa noite'), findsOneWidget);
      expect(find.text('Bom dia'), findsNothing);
    });

    testWidgets('shows the en-US date format', (tester) async {
      await pumpInApp(
        tester,
        const TodayHeader(),
        locale: const Locale('en'),
        now: DateTime(2026, 10, 15, 20),
      );
      expect(find.text('Thursday, October 15'), findsOneWidget);
      expect(find.text('Good evening'), findsOneWidget);
    });

    testWidgets('the logo is announced as "Habloom"', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpInApp(tester, const TodayHeader());

      expect(find.byType(HabloomLogo), findsOneWidget);
      expect(find.bySemanticsLabel('Habloom'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('HabitIconTile', () {
    testWidgets('is 44x44 with the accent colors', (tester) async {
      await pumpInApp(
        tester,
        const Center(child: HabitIconTile(icon: HabitIcon.water)),
      );

      expect(tester.getSize(find.byType(HabitIconTile)), const Size(44, 44));
      final context = tester.element(find.byType(HabitIconTile));
      final icon = tester.widget<Icon>(find.byIcon(HabitIcon.water.iconData));
      expect(
        icon.color,
        context.habitAccentColors.foreground(HabitAccent.blue),
      );
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(HabitIconTile),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(
        (box.decoration as BoxDecoration).color,
        context.habitAccentColors.tint(HabitAccent.blue),
      );
    });

    testWidgets('muted uses the secondary text on the muted surface', (
      tester,
    ) async {
      await pumpInApp(
        tester,
        const Center(child: HabitIconTile(icon: HabitIcon.water, muted: true)),
      );

      final context = tester.element(find.byType(HabitIconTile));
      final icon = tester.widget<Icon>(find.byIcon(HabitIcon.water.iconData));
      expect(icon.color, context.habloomColors.textSecondary);
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(HabitIconTile),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(
        (box.decoration as BoxDecoration).color,
        context.habloomColors.surfaceMuted,
      );
    });
  });
}
