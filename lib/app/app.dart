import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habloom/app/locale_resolution.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/features/reminders/application/reminder_actions.dart';
import 'package:habloom/features/reminders/application/reminder_startup.dart';
import 'package:habloom/features/reminders/application/reminder_sync.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

class HabloomApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<HabloomApp> createState() => _HabloomAppState();
}

class _HabloomAppState extends ConsumerState<HabloomApp> {
  StreamSubscription<void>? _openToday;

  @override
  void initState() {
    super.initState();
    // Subscribed before the reminder startup runs, so a cold start from a
    // notification tap also lands on Today (AC13).
    _openToday = ref
        .read(reminderActionsProvider.notifier)
        .openTodayRequests
        .listen((_) => ref.read(routerProvider).go(AppRoutes.today));
  }

  @override
  void dispose() {
    unawaited(_openToday?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Open the database at startup rather than on first use.
    ref
      ..watch(appDatabaseProvider)
      // Keep reminders in sync for the app's lifetime and start the plugin.
      ..watch(reminderSyncProvider)
      ..watch(reminderStartupProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildAppTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (deviceLocale, _) =>
          resolveAppLocale(deviceLocale),
      debugShowCheckedModeBanner: false,
    );
  }
}
