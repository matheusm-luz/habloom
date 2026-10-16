import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Scaffold with the bottom navigation bar around the current tab.
class HomeShell extends StatelessWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) => navigationShell.goBranch(
    index,
    // Tapping the current tab again returns it to its first screen.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: [
          NavigationDestination(
            icon: const Icon(LucideIcons.sun),
            label: l10n.navToday,
          ),
          NavigationDestination(
            icon: const Icon(LucideIcons.calendarDays),
            label: l10n.navAgenda,
          ),
          NavigationDestination(
            icon: const Icon(LucideIcons.chartColumn),
            label: l10n.navMetrics,
          ),
        ],
      ),
    );
  }
}
