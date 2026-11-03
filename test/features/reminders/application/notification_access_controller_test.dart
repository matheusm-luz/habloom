import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/reminders/application/notification_access_controller.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';

import '../../../helpers/fake_reminders.dart';
import '../../../helpers/provider_helpers.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late FakeNotificationAccessGateway gateway;
  late ProviderContainer container;

  setUp(() {
    gateway = FakeNotificationAccessGateway(state: NotificationAccess.denied);
    container = ProviderContainer.test(
      overrides: fakeReminderOverrides(gateway: gateway),
    )..listen(notificationAccessControllerProvider, (_, _) {});
  });

  NotificationAccessController controller() =>
      container.read(notificationAccessControllerProvider.notifier);

  Future<NotificationAccess> access() =>
      container.read(notificationAccessControllerProvider.future);

  test('starts from the gateway state', () async {
    expect(await access(), NotificationAccess.denied);
    expect(gateway.requestCount, 0);
  });

  test("request updates to the gateway's result", () async {
    await access();
    gateway.requestResult = NotificationAccess.blocked;
    await controller().request();
    expect(await access(), NotificationAccess.blocked);
    expect(gateway.requestCount, 1);
  });

  test('openSettings delegates', () async {
    await access();
    await controller().openSettings();
    expect(gateway.openSettingsCount, 1);
  });

  test('resume reads the state again', () async {
    await access();
    gateway.state = NotificationAccess.granted;
    const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(binding.handleAppLifecycleStateChanged);

    await eventually(
      () =>
          container.read(notificationAccessControllerProvider).value ==
          NotificationAccess.granted,
    );
  });
}
