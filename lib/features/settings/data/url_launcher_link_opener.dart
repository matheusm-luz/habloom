import 'package:flutter/services.dart';
import 'package:habloom/features/settings/domain/link_opener.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens links in the browser (or another external app) with `url_launcher`.
final class UrlLauncherLinkOpener implements LinkOpener {
  const new();

  @override
  Future<bool> open(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}
