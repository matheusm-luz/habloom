import 'package:habloom/features/settings/data/package_info_app_info_source.dart';
import 'package:habloom/features/settings/data/url_launcher_link_opener.dart';
import 'package:habloom/features/settings/domain/app_info_source.dart';
import 'package:habloom/features/settings/domain/app_version.dart';
import 'package:habloom/features/settings/domain/link_opener.dart';
import 'package:habloom/features/settings/domain/privacy_policy.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_providers.g.dart';

/// Where the installed version comes from. Tests override it.
@Riverpod(keepAlive: true)
AppInfoSource appInfoSource(Ref ref) => const PackageInfoAppInfoSource();

/// The installed version name and code, read once per app run. A failure is
/// final (no retry): About then hides the version line.
@Riverpod(keepAlive: true, retry: noRetry)
Future<AppVersion> appVersion(Ref ref) =>
    ref.watch(appInfoSourceProvider).read();

/// A provider retry policy that never retries.
Duration? noRetry(int retryCount, Object error) => null;

/// Opens web links in the browser. Tests override it.
@Riverpod(keepAlive: true)
LinkOpener linkOpener(Ref ref) => const UrlLauncherLinkOpener();

/// Opens the privacy policy in the user's language.
@riverpod
PrivacyPolicyLauncher privacyPolicyLauncher(Ref ref) =>
    PrivacyPolicyLauncher(ref.watch(linkOpenerProvider));

/// Opens the privacy policy page for a language through a [LinkOpener].
final class PrivacyPolicyLauncher {
  const new(this._opener);

  final LinkOpener _opener;

  /// Opens the page for [languageCode] (see [privacyPolicyUrl]). Returns
  /// `false` when no app could open it.
  Future<bool> open(String languageCode) =>
      _opener.open(privacyPolicyUrl(languageCode));
}
