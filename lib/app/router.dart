import 'package:go_router/go_router.dart';
import 'package:habloom/app/home_shell.dart';
import 'package:habloom/features/agenda/presentation/agenda_screen.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';
import 'package:habloom/features/metrics/presentation/metrics_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

abstract final class AppRoutes {
  static const today = '/today';
  static const agenda = '/agenda';
  static const metrics = '/metrics';
}

/// The app router: a bottom-navigation shell with one branch (and one
/// `Navigator`) per tab, so each tab keeps its state.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(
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
