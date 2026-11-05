import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/features/reminders/application/reminder_actions.dart';
import 'package:habloom/features/reminders/application/reminder_startup.dart';

import '../../../helpers/fake_clock.dart';
import '../../../helpers/fake_notifications_plugin.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const bodyTap = NotificationResponse(
    notificationResponseType: NotificationResponseType.selectedNotification,
  );

  late AppDatabase db;
  late FakeNotificationsPlugin plugin;
  late ProviderContainer container;

  setUp(() {
    db = createTestDatabase();
    plugin = FakeNotificationsPlugin();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 11, 5, 9))),
        ...fakeReminderOverrides(plugin: plugin),
      ],
    );
  });
  tearDown(() => db.close());

  test('a cold start from a notification resolves to true and handles the '
      'tap', () async {
    plugin.launchDetails = const NotificationAppLaunchDetails(
      true,
      notificationResponse: bodyTap,
    );
    var todayRequests = 0;
    final subscription = container
        .read(reminderActionsProvider.notifier)
        .openTodayRequests
        .listen((_) => todayRequests += 1);
    addTearDown(subscription.cancel);

    expect(await container.read(reminderStartupProvider.future), isTrue);
    await pumpEventQueue();
    expect(todayRequests, 1);
  });

  test('no launch details resolves to false', () async {
    expect(await container.read(reminderStartupProvider.future), isFalse);
  });

  test('launch details not from a notification resolve to false', () async {
    plugin.launchDetails = const NotificationAppLaunchDetails(false);
    expect(await container.read(reminderStartupProvider.future), isFalse);
  });
}
