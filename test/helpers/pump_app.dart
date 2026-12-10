import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/app.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

import 'fake_backup_files.dart';
import 'fake_notifications_plugin.dart';
import 'fake_reminders.dart';
import 'fake_settings.dart';
import 'provider_helpers.dart';
import 'test_database.dart';

/// The "now" every widget test sees unless it passes its own.
final defaultTestNow = DateTime(2026, 10, 15, 9);

/// Pumps [HabloomApp] with an in-memory database, a clock and the given
/// device locale (pt-BR by default), and waits for it to settle.
///
/// The clock is [clock] if given (a `FakeClock` for tests that move time),
/// otherwise a [FixedClock] at [now] (or [defaultTestNow]).
///
/// Notifications go to [reminderScheduler], [notificationAccess] and
/// [notificationsPlugin] (fresh fakes, access granted, unless given); the
/// backup file pickers to [backupFiles] (a fresh fake unless given). The
/// installed version and the link opener are fakes (`fake_settings.dart`).
///
/// [onboarding] is stored before the first frame: [OnboardingDone] by
/// default, so the app opens Today; `null` leaves it unset, as on a fresh
/// install (spec 008).
///
/// Returns the [ProviderContainer] so tests can inspect providers.
Future<ProviderContainer> pumpHabloomApp(
  WidgetTester tester, {
  Locale deviceLocale = const Locale('pt', 'BR'),
  DateTime? now,
  Clock? clock,
  AppDatabase? database,
  FakeReminderScheduler? reminderScheduler,
  FakeNotificationAccessGateway? notificationAccess,
  FakeNotificationsPlugin? notificationsPlugin,
  FakeBackupFiles? backupFiles,
  OnboardingProgress? onboarding = const OnboardingDone(),
}) async {
  final db = database ?? createTestDatabase();
  addTearDown(() => tester.runAsync(db.close));
  await tester.runAsync(() => seedOnboardingProgress(db, onboarding));

  tester.platformDispatcher.localesTestValue = [deviceLocale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(
          clock ?? FixedClock(now ?? defaultTestNow),
        ),
        ...fakeReminderOverrides(
          scheduler: reminderScheduler,
          gateway: notificationAccess,
          plugin: notificationsPlugin,
        ),
        ...fakeBackupOverrides(files: backupFiles),
        ...fakeSettingsOverrides(),
      ],
      child: const HabloomApp(),
    ),
  );
  await tester.pumpAndSettle();

  return ProviderScope.containerOf(tester.element(find.byType(HabloomApp)));
}

/// Pumps [child] alone inside the app theme and localizations, in a
/// [Scaffold], with a [ProviderScope] holding an in-memory database and a
/// clock, and fake notifications and backup files as [pumpHabloomApp] has,
/// plus any extra [overrides]. For widget tests that do not need the router.
Future<ProviderContainer> pumpInApp(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('pt'),
  DateTime? now,
  Clock? clock,
  AppDatabase? database,
  FakeReminderScheduler? reminderScheduler,
  FakeNotificationAccessGateway? notificationAccess,
  FakeBackupFiles? backupFiles,
  List<Override> overrides = const [],
}) async {
  final db = database ?? createTestDatabase();
  addTearDown(() => tester.runAsync(db.close));

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(
          clock ?? FixedClock(now ?? defaultTestNow),
        ),
        ...fakeReminderOverrides(
          scheduler: reminderScheduler,
          gateway: notificationAccess,
        ),
        ...fakeBackupOverrides(files: backupFiles),
        ...overrides,
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();

  return ProviderScope.containerOf(tester.element(find.byWidget(child)));
}

/// Lets pending database work finish, then pumps until the UI settles.
///
/// Tests seed through `tester.runAsync`, so Drift runs in the real zone and a
/// new query (opening the edit form, a write) only completes once the real
/// event loop gets a turn.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}
