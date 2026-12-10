import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/home_shell.dart';
import 'package:habloom/app/launch_screen.dart';
import 'package:habloom/features/backup/presentation/backup_screen.dart';
import 'package:habloom/features/habits/presentation/agenda_screen.dart';
import 'package:habloom/features/habits/presentation/habit_detail_screen.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/metrics_screen.dart';
import 'package:habloom/features/habits/presentation/onboarding_screen.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';
import 'package:habloom/features/settings/presentation/about_screen.dart';
import 'package:habloom/features/settings/presentation/settings_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

/// The app's top-level navigator, above the bottom-navigation shell. Routes
/// with `parentNavigatorKey: rootNavigatorKey` cover the bottom bar.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

abstract final class AppRoutes {
  /// The launch screen: decides between Today and the onboarding (spec 008).
  static const start = '/start';

  /// The first-run flow, outside the shell (no bottom bar).
  static const onboarding = '/onboarding';

  static const today = '/today';
  static const agenda = '/agenda';
  static const metrics = '/metrics';
  static const newHabit = '/today/habits/new';

  /// "Configurações" (spec 009), opened from the Today header.
  static const settings = '/today/settings';

  /// "Backup e dados" (spec 007), opened from Configurações.
  static const settingsBackup = '/today/settings/backup';

  /// "Sobre o Habloom" (spec 009), opened from Configurações.
  static const about = '/today/settings/about';

  /// Flutter's open-source licenses page, opened from About.
  static const licenses = '/today/settings/about/licenses';

  static String habitDetail(String habitId) => '/today/habits/$habitId';

  static String editHabit(String habitId) => '/today/habits/$habitId/edit';

  /// New habit opened from the Agenda branch.
  static const agendaNewHabit = '/agenda/habits/new';

  /// Habit detail opened from the Agenda branch. Edit opens under it.
  static String agendaHabitDetail(String habitId) => '/agenda/habits/$habitId';

  /// New habit opened from the Metrics branch.
  static const metricsNewHabit = '/metrics/habits/new';

  /// Habit detail opened from the Metrics branch. Edit opens under it.
  static String metricsHabitDetail(String habitId) =>
      '/metrics/habits/$habitId';
}

/// New habit, Habit detail and Edit habit, on the root navigator (they cover
/// the bottom bar). Mounted under `/today`, `/agenda` and `/metrics`, so each tab
/// opens them in its own branch and keeps its state underneath.
List<RouteBase> _habitRoutes() => [
  GoRoute(
    path: 'habits/new',
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => MaterialPage<void>(
      key: state.pageKey,
      fullscreenDialog: true,
      child: const HabitFormScreen(),
    ),
  ),
  // Declared after 'habits/new', so "new" is never an id.
  GoRoute(
    path: 'habits/:habitId',
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => MaterialPage<void>(
      key: state.pageKey,
      child: HabitDetailScreen(habitId: state.pathParameters['habitId']!),
    ),
    routes: [
      GoRoute(
        path: 'edit',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: HabitFormScreen(habitId: state.pathParameters['habitId']),
        ),
      ),
    ],
  ),
];

/// The app router: a bottom-navigation shell with one branch (and one
/// `Navigator`) per tab, so each tab keeps its state.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.start,
    routes: [
      // Leaving either uses `go`, which replaces the whole stack: back on
      // Today then closes the app (spec 008 AC10).
      GoRoute(
        path: AppRoutes.start,
        builder: (context, state) => const LaunchScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.today,
                builder: (context, state) => const TodayScreen(),
                routes: [
                  // Declared before the habit routes; on the root
                  // navigator, they cover the bottom bar.
                  GoRoute(
                    path: 'settings',
                    parentNavigatorKey: rootNavigatorKey,
                    pageBuilder: (context, state) => MaterialPage<void>(
                      key: state.pageKey,
                      child: const SettingsScreen(),
                    ),
                    routes: [
                      GoRoute(
                        path: 'backup',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (context, state) => MaterialPage<void>(
                          key: state.pageKey,
                          child: const BackupScreen(),
                        ),
                      ),
                      GoRoute(
                        path: 'about',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (context, state) => MaterialPage<void>(
                          key: state.pageKey,
                          child: const AboutScreen(),
                        ),
                        routes: [
                          GoRoute(
                            path: 'licenses',
                            parentNavigatorKey: rootNavigatorKey,
                            pageBuilder: (context, state) => MaterialPage<void>(
                              key: state.pageKey,
                              child: const LicensePage(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ..._habitRoutes(),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.agenda,
                builder: (context, state) => const AgendaScreen(),
                routes: _habitRoutes(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.metrics,
                builder: (context, state) => const MetricsScreen(),
                routes: _habitRoutes(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
