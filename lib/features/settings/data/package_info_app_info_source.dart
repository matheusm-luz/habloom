import 'package:habloom/features/settings/domain/app_info_source.dart';
import 'package:habloom/features/settings/domain/app_version.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Reads the installed version from the platform (`versionName` and
/// `versionCode` on Android).
final class PackageInfoAppInfoSource implements AppInfoSource {
  const new();

  @override
  Future<AppVersion> read() async {
    final info = await PackageInfo.fromPlatform();
    return AppVersion(info.version, int.parse(info.buildNumber));
  }
}
