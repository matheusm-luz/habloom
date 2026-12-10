import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/settings/domain/privacy_policy.dart';

import '../../tool/check_privacy_policy.dart';

void main() {
  const fixtures = 'test/tool/fixtures/privacy';
  final ptHtml = File('$fixtures/index.html').readAsStringSync();
  final enHtml = File('$fixtures/en/index.html').readAsStringSync();
  final ptUrl = privacyPolicyUrl('pt');
  final enUrl = privacyPolicyUrl('en');

  List<PolicyProblem> check({String? pt, String? en}) => checkPrivacyPolicy(
    pt: (url: ptUrl, html: pt ?? ptHtml),
    en: (url: enUrl, html: en ?? enHtml),
  );

  Set<(PolicyRule, Uri)> rules(List<PolicyProblem> problems) => {
    for (final problem in problems) (problem.rule, problem.url),
  };

  test('a valid pt-BR and en-US pair passes', () {
    expect(check(), isEmpty);
  });

  group('lang', () {
    test('the pt page must say pt-BR', () {
      final problems = check(
        pt: ptHtml.replaceFirst('lang="pt-BR"', 'lang="pt"'),
      );
      expect(rules(problems), {(PolicyRule.lang, ptUrl)});
      expect(problems.single.detail, contains('pt-BR'));
    });

    test('the en page must say en-US, not en', () {
      expect(
        rules(check(en: enHtml.replaceFirst('lang="en-US"', 'lang="en"'))),
        {(PolicyRule.lang, enUrl)},
      );
    });

    test('the en page must not say pt-BR', () {
      expect(
        rules(check(en: enHtml.replaceFirst('lang="en-US"', 'lang="pt-BR"'))),
        {(PolicyRule.lang, enUrl)},
      );
    });
  });

  group('contact', () {
    test('a page with no mailto: fails', () {
      final pt = ptHtml.replaceAll('mailto:', 'https://');
      expect(rules(check(pt: pt)), {(PolicyRule.contact, ptUrl)});
    });

    test('different mailto: on the two pages fails', () {
      final en = enHtml.replaceAll(
        'mailto:contato@habloom-fixture.dev',
        'mailto:other@habloom-fixture.dev',
      );
      expect(rules(check(en: en)), {(PolicyRule.sameContact, enUrl)});
    });

    test('the contact comparison ignores letter case', () {
      final en = enHtml.replaceAll(
        'mailto:contato@habloom-fixture.dev',
        'mailto:Contato@Habloom-Fixture.dev',
      );
      expect(check(en: en), isEmpty);
    });
  });

  group('placeholders', () {
    for (final placeholder in ['TODO', 'example.com', '{{ email }}']) {
      test('"$placeholder" fails', () {
        final pt = ptHtml.replaceFirst('</body>', '<p>$placeholder</p></body>');
        expect(rules(check(pt: pt)), {(PolicyRule.placeholder, ptUrl)});
      });
    }
  });

  group('cross-links', () {
    test('the pt page must link to the en page', () {
      final pt = ptHtml.replaceFirst('href="en/"', 'href="#"');
      expect(rules(check(pt: pt)), {(PolicyRule.crossLink, ptUrl)});
    });

    test('the en page must link to the pt page', () {
      final en = enHtml.replaceFirst('href="../"', 'href="./"');
      expect(rules(check(en: en)), {(PolicyRule.crossLink, enUrl)});
    });

    test('absolute links count too', () {
      final pt = ptHtml.replaceFirst('href="en/"', 'href="$enUrl"');
      final en = enHtml.replaceFirst('href="../"', 'href="$ptUrl"');
      expect(check(pt: pt, en: en), isEmpty);
    });
  });

  test('every failed rule is reported, naming the rule and the page', () {
    final problems = check(
      pt: ptHtml
          .replaceFirst('lang="pt-BR"', 'lang="en"')
          .replaceFirst('href="en/"', 'href="#"'),
    );
    expect(rules(problems), {
      (PolicyRule.lang, ptUrl),
      (PolicyRule.crossLink, ptUrl),
    });
    expect(problems.first.toString(), startsWith('lang: $ptUrl'));
  });
}
