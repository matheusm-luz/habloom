import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:habloom/features/settings/application/settings_providers.dart';
import 'package:habloom/features/settings/domain/app_info_source.dart';
import 'package:habloom/features/settings/domain/app_version.dart';
import 'package:habloom/features/settings/domain/link_opener.dart';

/// An [AppInfoSource] that answers with [version], or fails with [error].
/// When [gate] is set, [read] waits for it first. [reads] counts the calls.
class FakeAppInfoSource implements AppInfoSource {
  new([this.version = const AppVersion('1.0.0', 1)]);

  AppVersion version;
  Exception? error;
  Completer<void>? gate;
  int reads = 0;

  @override
  Future<AppVersion> read() async {
    reads++;
    await gate?.future;
    if (error case final error?) throw error;
    return version;
  }
}

/// A [LinkOpener] that records every URL and answers with [result].
class RecordingLinkOpener implements LinkOpener {
  bool result = true;
  final List<Uri> opened = [];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return result;
  }
}

/// Overrides that keep `package_info_plus` and `url_launcher` out of tests.
List<Override> fakeSettingsOverrides({
  AppInfoSource? appInfo,
  LinkOpener? linkOpener,
}) => [
  appInfoSourceProvider.overrideWithValue(appInfo ?? FakeAppInfoSource()),
  linkOpenerProvider.overrideWithValue(linkOpener ?? RecordingLinkOpener()),
];
