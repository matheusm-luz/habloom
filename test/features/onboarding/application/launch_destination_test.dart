import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/features/habits/data/drift_habit_repository.dart';
import 'package:habloom/features/onboarding/application/launch_destination.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:habloom/features/reminders/application/reminder_startup.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/fake_notifications_plugin.dart';
import '../../../helpers/habit_fixtures.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeNotificationsPlugin plugin;
  final clock = FakeClock(DateTime(2026, 11, 5, 9));

  setUp(() {
    db = createTestDatabase();
    plugin = FakeNotificationsPlugin();
  });
  tearDown(() => db.close());

  ProviderContainer container({bool startupThrows = false}) =>
      ProviderContainer.test(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          ...fakeReminderOverrides(plugin: plugin),
          if (startupThrows)
            reminderStartupProvider.overrideWith(
              (ref) async => throw Exception('plugin failed'),
            ),
        ],
      );

  Future<LaunchDestination> destination({bool startupThrows = false}) =>
      container(startupThrows: startupThrows)
          .read(launchDestinationProvider.future);

  Future<OnboardingProgress> stored() => readOnboardingProgress(db);

  test('fresh install → onboarding, stored at welcome (AC1)', () async {
    expect(await destination(), LaunchDestination.onboarding);
    expect(
      await stored(),
      const OnboardingInProgress(
        OnboardingStep.welcome,
        permissionRequested: false,
      ),
    );
  });

  group('existing data → today, marked done (AC2)', () {
    test('an active habit', () async {
      await seedHabit(db, name: 'Ler');
      expect(await destination(), LaunchDestination.today);
      expect(await stored(), const OnboardingDone());
    });

    test('an archived habit', () async {
      await seedHabit(db, name: 'Ler', archived: true);
      expect(await destination(), LaunchDestination.today);
      expect(await stored(), const OnboardingDone());
    });

    test('a soft-deleted habit', () async {
      final habit = await seedHabit(db, name: 'Ler');
      await DriftHabitRepository(
        db.habitsDao,
        clock,
        UuidV7IdGenerator(),
      ).softDelete(habit.id);
      expect(await destination(), LaunchDestination.today);
      expect(await stored(), const OnboardingDone());
    });
  });

  test('done and no habits → today, unchanged (AC3, AC12)', () async {
    await seedOnboardingProgress(db, const OnboardingDone());
    expect(await destination(), LaunchDestination.today);
    expect(await stored(), const OnboardingDone());
  });

  test('in progress → onboarding, unchanged (AC11)', () async {
    const progress = OnboardingInProgress(
      OnboardingStep.firstHabit,
      permissionRequested: true,
    );
    await seedOnboardingProgress(db, progress);
    await seedHabit(db, name: 'Ler');
    expect(await destination(), LaunchDestination.onboarding);
    expect(await stored(), progress);
  });

  test('a notification launch → today, nothing stored (AC13)', () async {
    plugin.launchDetails = const NotificationAppLaunchDetails(true);
    expect(await destination(), LaunchDestination.today);
    expect(await stored(), const OnboardingNotStarted());
  });

  test('a failing plugin startup counts as a normal start', () async {
    expect(
      await destination(startupThrows: true),
      LaunchDestination.onboarding,
    );
  });

  test('stays loading while the plugin has not answered', () async {
    plugin.launchGate = Completer<void>();
    final c = container()..listen(launchDestinationProvider, (_, _) {});
    await pumpEventQueue();
    expect(c.read(launchDestinationProvider).isLoading, isTrue);

    plugin.launchGate!.complete();
    expect(
      await c.read(launchDestinationProvider.future),
      LaunchDestination.onboarding,
    );
  });
}
