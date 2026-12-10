// Checks the public privacy policy pages (spec 009, AC13) before the store
// listing goes live: both URLs answer HTTP 200, each page declares its
// language, both give the same `mailto:` contact, neither has a placeholder
// left, and each links to the other language. Exits with code 1 and prints
// every failed rule. Needs the network, so it is run by the release guide,
// not by CI.
//
// Usage: dart run tool/check_privacy_policy.dart
import 'dart:convert';
import 'dart:io';

import 'package:habloom/features/settings/domain/privacy_policy.dart';

/// A rule a policy page can break.
enum PolicyRule {
  /// The page answered with an HTTP status other than 200.
  httpStatus,

  /// `<html lang>` is not `pt-BR` (pt page) or `en-US` (en page).
  lang,

  /// The page has no `mailto:` contact.
  contact,

  /// The two pages give different `mailto:` contacts.
  sameContact,

  /// The page still holds a placeholder (`TODO`, `example.com`, `{{`).
  placeholder,

  /// The page does not link to the other language's page.
  crossLink,
}

/// One broken rule, on the page at [url].
final class PolicyProblem {
  const new(this.rule, this.url, this.detail);

  final PolicyRule rule;
  final Uri url;
  final String detail;

  @override
  String toString() => '${rule.name}: $url: $detail';
}

/// One fetched policy page.
typedef PolicyPage = ({Uri url, String html});

const _placeholders = ['TODO', 'example.com', '{{'];

/// The broken rules of the pt-BR page [pt] and the en-US page [en]; empty
/// when both are ready to publish.
List<PolicyProblem> checkPrivacyPolicy({
  required PolicyPage pt,
  required PolicyPage en,
}) {
  final problems = <PolicyProblem>[];

  for (final (page, lang, other) in [(pt, 'pt-BR', en), (en, 'en-US', pt)]) {
    final declared = RegExp(
      r'''<html[^>]*\blang\s*=\s*["']([^"']*)["']''',
      caseSensitive: false,
    ).firstMatch(page.html)?.group(1);
    if (declared != lang) {
      problems.add(
        PolicyProblem(
          PolicyRule.lang,
          page.url,
          'lang is ${declared ?? 'missing'}, expected $lang',
        ),
      );
    }

    if (_contact(page.html) == null) {
      problems.add(
        PolicyProblem(PolicyRule.contact, page.url, 'no mailto: contact'),
      );
    }

    for (final placeholder in _placeholders) {
      if (page.html.contains(placeholder)) {
        problems.add(
          PolicyProblem(
            PolicyRule.placeholder,
            page.url,
            'contains "$placeholder"',
          ),
        );
      }
    }

    final links = RegExp(
      r'''href\s*=\s*["']([^"']*)["']''',
      caseSensitive: false,
    ).allMatches(page.html).map((m) => page.url.resolve(m.group(1)!));
    if (!links.any((link) => _samePage(link, other.url))) {
      problems.add(
        PolicyProblem(
          PolicyRule.crossLink,
          page.url,
          'no link to ${other.url}',
        ),
      );
    }
  }

  final ptContact = _contact(pt.html);
  final enContact = _contact(en.html);
  if (ptContact != null && enContact != null && ptContact != enContact) {
    problems.add(
      PolicyProblem(
        PolicyRule.sameContact,
        en.url,
        'mailto:$enContact differs from mailto:$ptContact',
      ),
    );
  }
  return problems;
}

/// The first `mailto:` address in [html], lower-cased, or `null`.
String? _contact(String html) => RegExp(
  r'''mailto:([^"'?\s>]+)''',
  caseSensitive: false,
).firstMatch(html)?.group(1)?.toLowerCase();

/// Whether [a] and [b] are the same page, ignoring query and fragment.
bool _samePage(Uri a, Uri b) =>
    a.scheme == b.scheme && a.host == b.host && a.path == b.path;

Future<void> main() async {
  final client = HttpClient();
  final problems = <PolicyProblem>[];
  final pages = <PolicyPage>[];
  try {
    for (final url in [privacyPolicyUrl('pt'), privacyPolicyUrl('en')]) {
      final response = await (await client.getUrl(url)).close();
      final html = await response.transform(utf8.decoder).join();
      if (response.statusCode != HttpStatus.ok) {
        problems.add(
          PolicyProblem(
            PolicyRule.httpStatus,
            url,
            'HTTP ${response.statusCode}',
          ),
        );
      }
      pages.add((url: url, html: html));
    }
  } on IOException catch (error) {
    stderr.writeln('Could not fetch the privacy policy: $error');
    exitCode = 1;
    return;
  } finally {
    client.close();
  }

  problems.addAll(checkPrivacyPolicy(pt: pages[0], en: pages[1]));
  if (problems.isEmpty) {
    stdout.writeln('Privacy policy OK: ${pages[0].url} and ${pages[1].url}');
    return;
  }
  problems.forEach(stderr.writeln);
  exitCode = 1;
}
