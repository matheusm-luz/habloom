import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/settings/application/settings_providers.dart';
import 'package:habloom/features/settings/domain/app_version.dart';
import 'package:habloom/features/settings/domain/privacy_policy.dart';

import '../../../helpers/fake_settings.dart';

void main() {
  late FakeAppInfoSource appInfo;
  late RecordingLinkOpener opener;
  late ProviderContainer container;

  setUp(() {
    appInfo = FakeAppInfoSource(const AppVersion('1.2.3', 7));
    opener = RecordingLinkOpener();
    container = ProviderContainer.test(
      overrides: fakeSettingsOverrides(appInfo: appInfo, linkOpener: opener),
    );
  });

  test('appVersionProvider reads the installed version once', () async {
    expect(
      await container.read(appVersionProvider.future),
      const AppVersion('1.2.3', 7),
    );
    expect(
      await container.read(appVersionProvider.future),
      const AppVersion('1.2.3', 7),
    );
    expect(appInfo.reads, 1);
  });

  test('a version read error is final (no retry)', () async {
    appInfo.error = Exception('no package info');
    await expectLater(
      container.read(appVersionProvider.future),
      throwsException,
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(container.read(appVersionProvider), isA<AsyncError<AppVersion>>());
    expect(appInfo.reads, 1);
  });

  test('the privacy policy launcher opens the pt-BR page for pt', () async {
    expect(
      await container.read(privacyPolicyLauncherProvider).open('pt'),
      isTrue,
    );
    expect(opener.opened, [privacyPolicyUrl('pt')]);
  });

  test('the privacy policy launcher opens the en-US page for en', () async {
    expect(
      await container.read(privacyPolicyLauncherProvider).open('en'),
      isTrue,
    );
    expect(opener.opened, [privacyPolicyUrl('en')]);
  });

  test('the privacy policy launcher reports a failed open', () async {
    opener.result = false;
    expect(
      await container.read(privacyPolicyLauncherProvider).open('pt'),
      isFalse,
    );
  });
}
