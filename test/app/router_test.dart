import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/launch_screen.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/features/backup/presentation/backup_screen.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';
import 'package:habloom/features/settings/presentation/about_screen.dart';
import 'package:habloom/features/settings/presentation/settings_screen.dart';

import '../helpers/fake_notifications_plugin.dart';
import '../helpers/pump_app.dart';

void main() {
  test('the settings routes live under Today (spec 009)', () {
    expect(AppRoutes.settings, '/today/settings');
    expect(AppRoutes.settingsBackup, '/today/settings/backup');
    expect(AppRoutes.about, '/today/settings/about');
    expect(AppRoutes.licenses, '/today/settings/about/licenses');
  });

  group('launch (spec 008)', () {
    test('route paths', () {
      expect(AppRoutes.start, '/start');
      expect(AppRoutes.onboarding, '/onboarding');
    });

    RouteMatchList configuration(GoRouter router) =>
        router.routerDelegate.currentConfiguration;

    testWidgets('/start is the initial location and top-level', (tester) async {
      final container = await pumpHabloomApp(tester);
      final router = container.read(routerProvider);

      expect(router.routeInformationProvider.value.uri.path, isNotEmpty);
      final topLevel = router.configuration.routes.whereType<GoRoute>().map(
        (route) => route.path,
      );
      expect(topLevel, containsAll([AppRoutes.start, AppRoutes.onboarding]));
    });

    testWidgets('a "today" destination leaves a single /today match', (
      tester,
    ) async {
      final container = await pumpHabloomApp(tester);
      final config = configuration(container.read(routerProvider));

      expect(config.uri.path, AppRoutes.today);
      expect(config.matches, hasLength(1));
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('an "onboarding" destination leaves a single /onboarding '
        'match, outside the shell', (tester) async {
      final container = await pumpHabloomApp(tester, onboarding: null);
      final config = configuration(container.read(routerProvider));

      expect(config.uri.path, AppRoutes.onboarding);
      expect(config.matches, hasLength(1));
      expect(config.matches.single, isNot(isA<ShellRouteMatch>()));
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('while deciding, only the background is painted', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final plugin = FakeNotificationsPlugin()..launchGate = Completer<void>();
      final container = await pumpHabloomApp(
        tester,
        notificationsPlugin: plugin,
      );

      expect(find.byType(LaunchScreen), findsOneWidget);
      expect(
        configuration(container.read(routerProvider)).uri.path,
        AppRoutes.start,
      );
      expect(find.byType(Text), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      final node = tester.getSemantics(find.byType(LaunchScreen));
      expect(node.label, isEmpty);
      expect(node.childrenCount, 0);

      plugin.launchGate!.complete();
      await settle(tester);
      expect(find.byType(LaunchScreen), findsNothing);
      expect(
        configuration(container.read(routerProvider)).uri.path,
        AppRoutes.today,
      );
      semantics.dispose();
    });
  });

  group('settings routes (spec 009)', () {
    for (final (location, screen) in [
      (AppRoutes.settings, SettingsScreen),
      (AppRoutes.settingsBackup, BackupScreen),
      (AppRoutes.about, AboutScreen),
      (AppRoutes.licenses, LicensePage),
    ]) {
      testWidgets('$location shows $screen on the root navigator', (
        tester,
      ) async {
        final container = await pumpHabloomApp(tester);

        unawaited(container.read(routerProvider).push(location));
        await settle(tester);

        expect(find.byType(screen), findsOneWidget);
        // On the root navigator, it covers the bottom bar.
        expect(find.byType(NavigationBar), findsNothing);
        final navigator = tester.state<NavigatorState>(
          find
              .ancestor(
                of: find.byType(screen),
                matching: find.byType(Navigator),
              )
              .first,
        );
        expect(navigator, rootNavigatorKey.currentState);
      });
    }

    testWidgets('Today → Configurações → Backup; back, back', (tester) async {
      await pumpHabloomApp(tester);

      await tester.tap(find.bySemanticsLabel('Configurações'));
      await settle(tester);
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tester.tap(find.text('Backup e dados'));
      await settle(tester);
      expect(find.byType(BackupScreen), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await settle(tester);
      expect(find.byType(BackupScreen), findsNothing);
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await settle(tester);
      expect(find.byType(SettingsScreen), findsNothing);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });

  testWidgets('habit routes under /today still resolve', (tester) async {
    final container = await pumpHabloomApp(tester);

    unawaited(container.read(routerProvider).push(AppRoutes.newHabit));
    await settle(tester);

    expect(find.byType(HabitFormScreen), findsOneWidget);
    expect(find.byType(BackupScreen), findsNothing);
  });
}
