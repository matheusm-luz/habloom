import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/settings/app_settings_dao.dart';
import 'package:habloom/core/settings/app_settings_providers.dart';
import 'package:habloom/core/settings/app_settings_store.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/features/onboarding/application/onboarding_controller.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:habloom/features/reminders/application/notification_access_controller.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/fake_reminders.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

/// Records every `onboarding.progress` write with the controller state seen
/// at that moment, to prove each write happens before the state changes.
final class _RecordingDao extends AppSettingsDao {
  new(super.attachedDatabase, this.stateAtWrite);

  final OnboardingViewState? Function() stateAtWrite;
  final List<(OnboardingProgress, OnboardingViewState?)> writes = [];

  @override
  Future<void> upsert({
    required String key,
    required String value,
    required DateTime now,
    required String Function() newId,
  }) {
    if (key == OnboardingProgressCodec.settingsKey) {
      writes.add((OnboardingProgressCodec.decode(value), stateAtWrite()));
    }
    return super.upsert(key: key, value: value, now: now, newId: newId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeNotificationAccessGateway gateway;
  late _RecordingDao dao;
  late ProviderContainer container;
  OnboardingViewState? latest;

  setUp(() {
    db = createTestDatabase();
    gateway = FakeNotificationAccessGateway(state: NotificationAccess.blocked);
    latest = null;
    dao = _RecordingDao(db, () => latest);
    final clock = FakeClock(DateTime(2026, 11, 5, 9));
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        appSettingsStoreProvider.overrideWithValue(
          AppSettingsStore(dao, clock, UuidV7IdGenerator()),
        ),
        ...fakeReminderOverrides(gateway: gateway),
      ],
    );
  });
  tearDown(() => db.close());

  OnboardingInProgress at(OnboardingStep step, {bool requested = false}) =>
      OnboardingInProgress(step, permissionRequested: requested);

  Future<OnboardingViewState> start(OnboardingProgress progress) async {
    await seedOnboardingProgress(db, progress);
    container.listen(
      onboardingControllerProvider,
      (_, next) => latest = next.value,
      fireImmediately: true,
    );
    return await container.read(onboardingControllerProvider.future);
  }

  OnboardingController controller() =>
      container.read(onboardingControllerProvider.notifier);

  OnboardingViewState state() =>
      container.read(onboardingControllerProvider).requireValue;

  Future<OnboardingProgress> stored() => readOnboardingProgress(db);

  group('start and resume (AC11)', () {
    for (final step in [
      OnboardingStep.welcome,
      OnboardingStep.streakShield,
      OnboardingStep.firstHabit,
      OnboardingStep.notifications,
    ]) {
      test('resumes at ${step.key}', () async {
        final view = await start(at(step));
        expect(
          view,
          OnboardingViewState(
            step: step,
            showNotifications: true,
            position: step.index + 1,
            total: 4,
            finished: false,
          ),
        );
        expect(dao.writes, isEmpty);
      });
    }

    test('not started begins at welcome and stores it', () async {
      final view = await start(const OnboardingNotStarted());
      expect(view.step, OnboardingStep.welcome);
      expect(await stored(), at(OnboardingStep.welcome));
    });

    test('done is finished at once', () async {
      final view = await start(const OnboardingDone());
      expect(view.finished, isTrue);
    });
  });

  group('navigation (AC4, AC5)', () {
    test('next goes from welcome to streak and shield', () async {
      await start(at(OnboardingStep.welcome));
      await controller().next();
      expect(state().step, OnboardingStep.streakShield);
      expect(state().position, 2);
      expect(await stored(), at(OnboardingStep.streakShield));
    });

    test('back returns to welcome', () async {
      await start(at(OnboardingStep.streakShield));
      await controller().back();
      expect(state().step, OnboardingStep.welcome);
      expect(await stored(), at(OnboardingStep.welcome));
    });

    test('back on welcome does nothing', () async {
      await start(at(OnboardingStep.welcome));
      await controller().back();
      expect(state().step, OnboardingStep.welcome);
      expect(dao.writes, isEmpty);
    });

    for (final step in [OnboardingStep.welcome, OnboardingStep.streakShield]) {
      test('skip on ${step.key} marks done without asking', () async {
        await start(at(step));
        await controller().skip();
        expect(state().finished, isTrue);
        expect(await stored(), const OnboardingDone());
        expect(gateway.requestCount, 0);
      });
    }

    test('every method writes the key before the state changes', () async {
      await start(at(OnboardingStep.welcome));
      await controller().next();
      await controller().back();
      await controller().next();
      await controller().next();
      await controller().permissionRequestedInForm();
      await controller().skipHabit();

      expect(dao.writes.map((w) => w.$1), [
        at(OnboardingStep.streakShield),
        at(OnboardingStep.welcome),
        at(OnboardingStep.streakShield),
        at(OnboardingStep.firstHabit),
        at(OnboardingStep.firstHabit, requested: true),
        const OnboardingDone(),
      ]);
      expect(dao.writes.map((w) => (w.$2?.step, w.$2?.total)), [
        (OnboardingStep.welcome, 4),
        (OnboardingStep.streakShield, 4),
        (OnboardingStep.welcome, 4),
        (OnboardingStep.streakShield, 4),
        // Still 4 dots while the "requested" flag is being written.
        (OnboardingStep.firstHabit, 4),
        (OnboardingStep.firstHabit, 3),
      ]);
      expect(dao.writes.every((w) => w.$2?.finished == false), isTrue);
    });
  });

  group('first habit (AC6, AC7, AC9)', () {
    test('habitSaved goes to notifications when the step applies', () async {
      await start(at(OnboardingStep.firstHabit));
      await controller().habitSaved();
      expect(state().step, OnboardingStep.notifications);
      expect(state().position, 4);
      expect(await stored(), at(OnboardingStep.notifications));
    });

    test('skipHabit goes to notifications when the step applies', () async {
      await start(at(OnboardingStep.firstHabit));
      await controller().skipHabit();
      expect(state().step, OnboardingStep.notifications);
    });

    test('habitSaved finishes when the step does not apply', () async {
      gateway.state = NotificationAccess.granted;
      await start(at(OnboardingStep.firstHabit));
      expect(state().total, 3);
      await controller().habitSaved();
      expect(state().finished, isTrue);
      expect(await stored(), const OnboardingDone());
    });

    test('skipHabit finishes when the step does not apply', () async {
      gateway.runtimePermission = false;
      await start(at(OnboardingStep.firstHabit));
      await controller().skipHabit();
      expect(state().finished, isTrue);
      expect(await stored(), const OnboardingDone());
    });

    test('a request in the form drops the step: 4 → 3 dots', () async {
      await start(at(OnboardingStep.firstHabit));
      expect(state().total, 4);
      await controller().permissionRequestedInForm();
      expect(state().showNotifications, isFalse);
      expect(state().total, 3);
      expect(state().position, 3);
      expect(await stored(), at(OnboardingStep.firstHabit, requested: true));
      await controller().habitSaved();
      expect(state().finished, isTrue);
    });

    test('access becoming granted drops the step too', () async {
      await start(at(OnboardingStep.firstHabit));
      gateway.requestResult = NotificationAccess.granted;
      await container
          .read(notificationAccessControllerProvider.notifier)
          .request();
      await pumpEventQueue();
      expect(state().total, 3);
    });

    test('no runtime permission: 3 steps from the start', () async {
      gateway.runtimePermission = false;
      final view = await start(at(OnboardingStep.welcome));
      expect(view.total, 3);
      expect(view.showNotifications, isFalse);
    });

    test('resume at first habit keeps that step', () async {
      final view = await start(at(OnboardingStep.firstHabit, requested: true));
      expect(view.step, OnboardingStep.firstHabit);
      expect(view.total, 3);
      expect(dao.writes, isEmpty);
    });
  });

  group('notifications (AC8, AC11)', () {
    for (final answer in [
      NotificationAccess.granted,
      NotificationAccess.denied,
    ]) {
      test('allow asks once and finishes on ${answer.name}', () async {
        gateway.requestResult = answer;
        await start(at(OnboardingStep.notifications));
        await controller().allowNotifications();
        expect(gateway.requestCount, 1);
        expect(state().finished, isTrue);
        expect(await stored(), const OnboardingDone());
      });
    }

    test('allow finishes even when the request throws', () async {
      gateway.requestError = PlatformException(code: 'error');
      await start(at(OnboardingStep.notifications));
      await controller().allowNotifications();
      expect(gateway.requestCount, 1);
      expect(state().finished, isTrue);
      expect(await stored(), const OnboardingDone());
    });

    test('decline finishes without asking', () async {
      await start(at(OnboardingStep.notifications));
      await controller().declineNotifications();
      expect(gateway.requestCount, 0);
      expect(state().finished, isTrue);
      expect(await stored(), const OnboardingDone());
    });

    test('resume with access granted finishes at once', () async {
      gateway.state = NotificationAccess.granted;
      final view = await start(at(OnboardingStep.notifications));
      expect(view.finished, isTrue);
      expect(await stored(), const OnboardingDone());
    });

    test('resume after a request in the form finishes at once', () async {
      final view = await start(
        at(OnboardingStep.notifications, requested: true),
      );
      expect(view.finished, isTrue);
      expect(await stored(), const OnboardingDone());
    });
  });
}
