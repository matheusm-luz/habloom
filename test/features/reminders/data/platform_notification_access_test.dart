import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/reminders/data/platform_notification_access.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';

import '../../../helpers/fake_notifications_plugin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = PlatformNotificationAccess.channel;

  late FakeNotificationsPlugin plugin;
  late PlatformNotificationAccess access;
  Object? canAskAgain = true;
  Object? runtimePermission = true;

  void mockChannel(Future<Object?>? Function(MethodCall call)? handler) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, handler);

  setUp(() {
    canAskAgain = true;
    runtimePermission = true;
    plugin = FakeNotificationsPlugin();
    access = PlatformNotificationAccess(plugin: plugin);
    mockChannel(
      (call) async => switch (call.method) {
        'canAskAgain' => canAskAgain,
        'hasRuntimePermission' => runtimePermission,
        _ => throw MissingPluginException(),
      },
    );
  });
  tearDown(() => mockChannel(null));

  group('current', () {
    test('enabled → granted', () async {
      expect(await access.current(), NotificationAccess.granted);
    });

    test('not enabled and can ask again → denied', () async {
      plugin.android.enabled = false;
      expect(await access.current(), NotificationAccess.denied);
    });

    // Also Android 12 and below, where MainActivity always answers false.
    test('not enabled and cannot ask again → blocked', () async {
      plugin.android.enabled = false;
      canAskAgain = false;
      expect(await access.current(), NotificationAccess.blocked);
    });

    test('a missing channel maps to blocked, never throws', () async {
      plugin.android.enabled = false;
      mockChannel(null);
      expect(await access.current(), NotificationAccess.blocked);
    });
  });

  group('request', () {
    test('returns the state after the system dialog', () async {
      plugin.android
        ..enabled = false
        ..enabledAfterRequest = true;
      expect(await access.request(), NotificationAccess.granted);
      expect(plugin.android.requestCount, 1);
    });

    test('a denial that can be asked again stays denied', () async {
      plugin.android.enabled = false;
      expect(await access.request(), NotificationAccess.denied);
    });

    test('a permanent denial is blocked', () async {
      plugin.android.enabled = false;
      canAskAgain = false;
      expect(await access.request(), NotificationAccess.blocked);
    });
  });

  group('hasRuntimePermission', () {
    test('answers what MainActivity reports', () async {
      expect(await access.hasRuntimePermission(), isTrue);
      runtimePermission = false;
      expect(await access.hasRuntimePermission(), isFalse);
    });

    test('a PlatformException maps to false', () async {
      mockChannel((call) async => throw PlatformException(code: 'error'));
      expect(await access.hasRuntimePermission(), isFalse);
    });

    test('a missing channel maps to false', () async {
      mockChannel(null);
      expect(await access.hasRuntimePermission(), isFalse);
    });
  });

  test("openSettings opens the app's notification settings", () async {
    await access.openSettings();
    expect(plugin.android.openSettingsCount, 1);
  });
}
