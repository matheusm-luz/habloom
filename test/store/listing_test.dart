import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/png_size.dart';
import 'approved_copy.dart';

/// The Play Store listing in `store/android/` (spec 009, AC14), in the
/// fastlane `supply` layout.
void main() {
  const store = 'store/android';
  const locales = ['pt-BR', 'en-US'];

  group('images', () {
    test('the store icon is 512 × 512', () {
      expect(pngSize('$store/icon_512.png'), (width: 512, height: 512));
    });

    for (final locale in locales) {
      test('$locale feature graphic is 1024 × 500', () {
        expect(pngSize('$store/$locale/images/feature_graphic.png'), (
          width: 1024,
          height: 500,
        ));
      });
    }
  });

  group('phone screenshots', () {
    for (final locale in locales) {
      test('$locale has at least 4 screenshots of 1080 × 1920', () {
        final dir = Directory('$store/$locale/images/phone_screenshots');
        final shots =
            dir
                .listSync()
                .whereType<File>()
                .where((file) => file.path.endsWith('.png'))
                .toList()
              ..sort((a, b) => a.path.compareTo(b.path));
        expect(shots.length, greaterThanOrEqualTo(4));
        for (final (index, shot) in shots.indexed) {
          expect(
            shot.path.replaceAll(r'\', '/').split('/').last,
            '${index + 1}.png',
          );
          expect(pngSize(shot.path), (width: 1080, height: 1920));
        }
      });
    }
  });

  group('text', () {
    String read(String locale, String name) =>
        File('$store/$locale/$name.txt').readAsStringSync();

    /// Claims the app must not make: words that only appear negated.
    const negatedOnly = ['conta', 'login', 'account'];

    /// Claims the app must never make.
    final forbidden = RegExp(
      r'sincroniz|\bsync|nuvem|\bcloud|widget|\biOS\b|iPhone',
      caseSensitive: false,
    );

    /// Words that negate the next one ("sem conta", "no login").
    final negation = RegExp(r'\b(sem|no|without)\s+$', caseSensitive: false);

    for (final locale in locales) {
      group(locale, () {
        final copy = approvedCopy[locale]!;
        final title = read(locale, 'title');
        final short = read(locale, 'short_description');
        final full = read(locale, 'full_description');

        test('fits the Play limits (tags included)', () {
          expect(title.length, lessThanOrEqualTo(30));
          expect(short.length, lessThanOrEqualTo(80));
          expect(full.length, lessThanOrEqualTo(4000));
        });

        test('is the approved copy', () {
          expect(title, copy.title);
          expect(short, copy.short);
          expect(full, copy.full);
        });

        test('makes no forbidden claim', () {
          for (final text in [title, short, full]) {
            expect(forbidden.hasMatch(text), isFalse, reason: text);
            for (final word in negatedOnly) {
              for (final match in RegExp(
                '\\b$word\\b',
                caseSensitive: false,
              ).allMatches(text)) {
                final before = text.substring(0, match.start);
                expect(
                  negation.hasMatch(before),
                  isTrue,
                  reason: '"$word" must be negated: $text',
                );
              }
            }
          }
        });

        test('is UTF-8 with no trailing whitespace', () {
          for (final name in [
            'title',
            'short_description',
            'full_description',
          ]) {
            final bytes = File('$store/$locale/$name.txt').readAsBytesSync();
            final text = utf8.decode(bytes);
            expect(text, isNot(endsWith(' ')), reason: name);
            expect(text, isNot(endsWith('\n')), reason: name);
            expect(text, isNot(contains('\r')), reason: name);
            for (final line in text.split('\n')) {
              expect(line, equals(line.trimRight()), reason: name);
            }
          }
        });
      });
    }
  });
}
