import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the Android manifest entries reminders depend on (spec 006, AC11):
/// without them notifications are not shown after a reboot or an app update,
/// and the "Marcar como feito" action is never delivered.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  const plugin = 'com.dexterous.flutterlocalnotifications';

  /// The `<receiver>` element named [name], with its children.
  String? receiver(String name) => RegExp(
    '<receiver[^>]*android:name="${RegExp.escape(name)}"'
    r'[^>]*?(?:/>|>[\s\S]*?</receiver>)',
  ).firstMatch(manifest)?.group(0);

  for (final permission in [
    'android.permission.POST_NOTIFICATIONS',
    'android.permission.RECEIVE_BOOT_COMPLETED',
  ]) {
    test('declares $permission', () {
      expect(manifest, contains('<uses-permission android:name="$permission"'));
    });
  }

  test('declares the scheduled notification receiver', () {
    final element = receiver('$plugin.ScheduledNotificationReceiver');
    expect(element, isNotNull);
    expect(element, contains('android:exported="false"'));
  });

  test('declares the boot receiver with its intent filters', () {
    final element = receiver('$plugin.ScheduledNotificationBootReceiver');
    expect(element, isNotNull);
    expect(element, contains('android:exported="false"'));
    for (final action in [
      'android.intent.action.BOOT_COMPLETED',
      'android.intent.action.MY_PACKAGE_REPLACED',
      'android.intent.action.QUICKBOOT_POWERON',
      'com.htc.intent.action.QUICKBOOT_POWERON',
    ]) {
      expect(element, contains('<action android:name="$action"'));
    }
  });

  test('declares the action receiver', () {
    final element = receiver('$plugin.ActionBroadcastReceiver');
    expect(element, isNotNull);
    expect(element, contains('android:exported="false"'));
  });

  test('can see browsers on Android 11+ (spec 009, AC7)', () {
    final queries = RegExp(r'<queries>[\s\S]*?</queries>')
        .firstMatch(manifest)
        ?.group(0);
    expect(queries, isNotNull);
    final intents = RegExp(r'<intent>[\s\S]*?</intent>')
        .allMatches(queries!)
        .map((m) => m.group(0)!);
    expect(
      intents.any(
        (intent) =>
            intent.contains(
              '<action android:name="android.intent.action.VIEW"',
            ) &&
            intent.contains('<data android:scheme="https"'),
      ),
      isTrue,
    );
  });

  test('ships the notification small icon', () {
    expect(
      File('android/app/src/main/res/drawable/ic_stat_habloom.xml')
          .existsSync(),
      isTrue,
    );
  });
}
