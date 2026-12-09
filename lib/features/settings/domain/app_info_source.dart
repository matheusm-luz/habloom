import 'package:habloom/features/settings/domain/app_version.dart';

/// Where the installed app's version comes from.
abstract interface class AppInfoSource {
  /// The installed version name and code.
  Future<AppVersion> read();
}
