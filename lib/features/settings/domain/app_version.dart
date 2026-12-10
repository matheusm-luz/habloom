import 'package:meta/meta.dart';

/// The installed app's version: [name] is the user-facing `X.Y.Z` and [code]
/// the store's increasing build number (`pubspec.yaml` `version: name+code`).
@immutable
final class AppVersion {
  const new(this.name, this.code);

  final String name;
  final int code;

  @override
  bool operator ==(Object other) =>
      other is AppVersion && other.name == name && other.code == code;

  @override
  int get hashCode => Object.hash(name, code);

  @override
  String toString() => 'AppVersion($name, $code)';
}
