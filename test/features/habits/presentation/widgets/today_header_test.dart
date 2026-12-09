import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/habit_accent_colors.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/widgets/habloom_logo.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_tile.dart';
import 'package:habloom/features/habits/presentation/widgets/today_header.dart';
import 'package:habloom/features/settings/presentation/settings_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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

  group('settings entry point (spec 009, AC5)', () {
    Finder settingsButton() => find.ancestor(
      of: find.byIcon(LucideIcons.settings),
      matching: find.byType(IconButton),
    );

    testWidgets('a settings stroke icon labelled "Configurações", 48 dp', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpInApp(tester, const TodayHeader());

      final button = tester.widget<IconButton>(settingsButton());
      expect(button.tooltip, 'Configurações');
      final size = tester.getSize(settingsButton());
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(find.bySemanticsLabel('Configurações'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('opens Configurações over the bottom bar; back returns', (
      tester,
    ) async {
      await pumpHabloomApp(tester);

      await tester.tap(settingsButton());
      await settle(tester);

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // The app bar's back arrow, as the user sees it.
      expect(find.byType(BackButton), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await settle(tester);

      expect(find.byType(SettingsScreen), findsNothing);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });
}
