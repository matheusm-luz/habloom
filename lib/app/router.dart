import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/home_shell.dart';
import 'package:habloom/features/agenda/presentation/agenda_screen.dart';
import 'package:habloom/features/habits/presentation/habit_detail_screen.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';
import 'package:habloom/features/metrics/presentation/metrics_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

/// The app's top-level navigator, above the bottom-navigation shell. Routes
/// with `parentNavigatorKey: rootNavigatorKey` cover the bottom bar.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

abstract final class AppRoutes {
  static const today = '/today';
  static const agenda = '/agenda';
  static const metrics = '/metrics';
  static const newHabit = '/today/habits/new';

  static String habitDetail(String habitId) => '/today/habits/$habitId';

  static String editHabit(String habitId) => '/today/habits/$habitId/edit';
}

/// The app router: a bottom-navigation shell with one branch (and one
/// `Navigator`) per tab, so each tab keeps its state.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.today,
    routes: [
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
                      child: HabitDetailScreen(
                        habitId: state.pathParameters['habitId']!,
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (context, state) => MaterialPage<void>(
                          key: state.pageKey,
                          fullscreenDialog: true,
                          child: HabitFormScreen(
                            habitId: state.pathParameters['habitId'],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.agenda,
                builder: (context, state) => const AgendaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.metrics,
                builder: (context, state) => const MetricsScreen(),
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
