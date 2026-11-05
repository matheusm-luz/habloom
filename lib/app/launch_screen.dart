import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/features/onboarding/application/launch_destination.dart';

/// The first route: paints the background only while the app decides
/// between Today and the onboarding (a local read; the Android splash covers
/// most of it), then replaces itself with the destination.
class LaunchScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends ConsumerState<LaunchScreen> {
  bool _left = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(launchDestinationProvider, (_, next) {
      // A failure to decide opens Today: never block the app on it.
      final route = next.hasError
          ? AppRoutes.today
          : switch (next.value) {
              LaunchDestination.today => AppRoutes.today,
              LaunchDestination.onboarding => AppRoutes.onboarding,
              null => null,
            };
      if (route != null) _leave(route);
    }, fireImmediately: true);
  }

  void _leave(String route) {
    if (_left) return;
    _left = true;
    // Not during a build: the first value can arrive from initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(route);
    });
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: const SizedBox.expand(),
  );
}
