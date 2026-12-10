import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/settings/data/url_launcher_link_opener.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// Records [launchUrl] calls and answers with [result], or throws [error].
class _FakeUrlLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  bool result = true;
  PlatformException? error;
  final List<(String, LaunchOptions)> calls = [];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    calls.add((url, options));
    if (error case final error?) throw error;
    return result;
  }
}

void main() {
  late _FakeUrlLauncher platform;
  final url = Uri.parse('https://matheusm-luz.github.io/habloom-site/privacy/');

  setUp(() {
    platform = _FakeUrlLauncher();
    UrlLauncherPlatform.instance = platform;
  });

  test('opens the link in an external app and reports success', () async {
    expect(await const UrlLauncherLinkOpener().open(url), isTrue);
    expect(platform.calls, hasLength(1));
    final (launched, options) = platform.calls.single;
    expect(launched, url.toString());
    expect(options.mode, PreferredLaunchMode.externalApplication);
  });

  test('returns false when no app opens the link', () async {
    platform.result = false;
    expect(await const UrlLauncherLinkOpener().open(url), isFalse);
  });

  test('returns false when the platform throws', () async {
    platform.error = PlatformException(code: 'ACTIVITY_NOT_FOUND');
    expect(await const UrlLauncherLinkOpener().open(url), isFalse);
  });
}
