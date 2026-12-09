import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/widgets/flower_geometry.dart';

import '../../tool/brand/android_vectors.dart';

const _petal = 0xFFF6B26B;
const _centre = 0xFFFFE08A;
const _primary = 0xFF2E7D50;

/// A full circle as [AndroidVectors] writes it: `M cx,top A r,r 0 1,1 cx,
/// bottom A r,r 0 1,1 cx,top Z`.
final _circle = RegExp(
  r'M(-?[\d.]+),(-?[\d.]+) A([\d.]+),[\d.]+ 0 1,1 (-?[\d.]+),(-?[\d.]+) '
  r'A[\d.]+,[\d.]+ 0 1,1 -?[\d.]+,-?[\d.]+ Z',
);

typedef _Circle = ({double x, double y, double r});

List<_Circle> _circles(String data) => [
  for (final m in _circle.allMatches(data))
    (
      x: double.parse(m[1]!),
      y: double.parse(m[2]!) + double.parse(m[3]!),
      r: double.parse(m[3]!),
    ),
];

/// The `<path>` elements of [xml], each as its attribute map.
List<Map<String, String>> _paths(String xml) => [
  for (final m in RegExp(r'<path([\s\S]*?)/>').allMatches(xml))
    {
      for (final a in RegExp(r'android:(\w+)="([^"]*)"').allMatches(m[1]!))
        a[1]!: a[2]!,
    },
];

String? _attr(String xml, String name) =>
    RegExp('<vector[^>]*android:$name="([^"]*)"').firstMatch(xml)?[1];

void main() {
  group('launcher foreground', () {
    final xml = AndroidVectors.launcherForeground(
      petalColor: _petal,
      centerColor: _centre,
    );

    test('is a 108 × 108 dp vector', () {
      expect(_attr(xml, 'width'), '108.000dp');
      expect(_attr(xml, 'height'), '108.000dp');
      expect(_attr(xml, 'viewportWidth'), '108.000');
      expect(_attr(xml, 'viewportHeight'), '108.000');
    });

    test('the flower is centred, about 28 dp, inside the 33 dp safe zone', () {
      final circles = _paths(xml).expand((p) => _circles(p['pathData']!));
      final outer = circles
          .map(
            (c) =>
                math.sqrt(math.pow(c.x - 54, 2) + math.pow(c.y - 54, 2)) + c.r,
          )
          .reduce(math.max);
      expect(outer, lessThanOrEqualTo(AndroidVectors.safeRadius));
      expect(outer, closeTo(28, 0.01));
      final centre = _circles(_paths(xml).last['pathData']!).single;
      expect(centre.x, closeTo(54, 0.001));
      expect(centre.y, closeTo(54, 0.001));
    });

    test('uses only the petal and centre colours', () {
      final paths = _paths(xml);
      expect(paths, hasLength(2));
      expect(paths.first['fillColor'], '#FFF6B26B');
      expect(_circles(paths.first['pathData']!), hasLength(5));
      expect(paths.last['fillColor'], '#FFFFE08A');
      expect(_circles(paths.last['pathData']!), hasLength(1));
      expect(xml, isNot(contains('strokeColor')));
    });
  });

  group('silhouette', () {
    for (final (name, build, size) in [
      ('monochrome', AndroidVectors.launcherMonochrome, 108.0),
      ('notification', AndroidVectors.notificationIcon, 24.0),
    ]) {
      group(name, () {
        final xml = build();

        test('is ${size.toStringAsFixed(0)} dp', () {
          expect(_attr(xml, 'width'), '${size.toStringAsFixed(3)}dp');
          expect(_attr(xml, 'viewportWidth'), size.toStringAsFixed(3));
        });

        test('is one even-odd path in one colour', () {
          final paths = _paths(xml);
          expect(paths, hasLength(1));
          expect(paths.single['fillType'], 'evenOdd');
          expect(paths.single['fillColor'], '#FFFFFFFF');
          expect(xml, isNot(contains('strokeColor')));
        });

        test(
          'petal arcs, a ring cut-out of the gap width, then the centre',
          () {
            final scale = size == 24 ? 1.0 : 28 / FlowerGeometry.outerRadius;
            final data = _paths(xml).single['pathData']!;
            final arcs = RegExp(r'A([\d.]+),')
                .allMatches(data.split('Z').first);
            expect(arcs, hasLength(5));
            for (final arc in arcs) {
              expect(
                double.parse(arc[1]!),
                closeTo(FlowerGeometry.petalRadius * scale, 0.001),
              );
            }
            final circles = _circles(data);
            expect(circles, hasLength(2));
            expect(
              circles.first.r,
              closeTo(
                (FlowerGeometry.centerRadius + FlowerGeometry.defaultGapWidth) *
                    scale,
                0.001,
              ),
            );
            expect(
              circles.last.r,
              closeTo(FlowerGeometry.centerRadius * scale, 0.001),
            );
          },
        );
      });
    }

    test('the ring follows the geometry gap width', () {
      final xml = AndroidVectors.notificationIcon(
        geometry: const FlowerGeometry(gapWidth: 1.5),
      );
      expect(_circles(_paths(xml).single['pathData']!).first.r, 4.5);
    });
  });

  group('launch flower', () {
    final xml = AndroidVectors.launchFlower(
      petalColor: _petal,
      centerColor: _centre,
      backgroundColor: _primary,
    );

    test('is 160 dp', () {
      expect(_attr(xml, 'width'), '160.000dp');
      expect(_attr(xml, 'height'), '160.000dp');
    });

    test('is the foreground flower on a primary circle', () {
      final paths = _paths(xml);
      expect(paths, hasLength(3));
      expect(paths.first['fillColor'], '#FF2E7D50');
      final circle = _circles(paths.first['pathData']!).single;
      const half = AndroidVectors.launchCanvas / 2;
      expect(circle.r, closeTo(half, 0.001));
      expect(circle.x, closeTo(half, 0.001));
      expect(paths[1]['fillColor'], '#FFF6B26B');
      expect(paths[2]['fillColor'], '#FFFFE08A');
      // Same flower size as the foreground, relative to the 108 dp canvas.
      final petals = _circles(paths[1]['pathData']!);
      expect(petals.first.r, closeTo(3.6 * 28 / 9.1, 0.001));
    });
  });

  test('output is deterministic with fixed decimals', () {
    final all = [
      AndroidVectors.launcherForeground(
        petalColor: _petal,
        centerColor: _centre,
      ),
      AndroidVectors.launcherMonochrome(),
      AndroidVectors.notificationIcon(),
      AndroidVectors.launchFlower(
        petalColor: _petal,
        centerColor: _centre,
        backgroundColor: _primary,
      ),
    ];
    expect(AndroidVectors.notificationIcon(), all[2]);
    expect(AndroidVectors.launcherMonochrome(), all[1]);
    for (final xml in all) {
      final body = xml.substring(xml.indexOf('<vector'));
      for (final number in RegExp(r'\d+\.\d+').allMatches(body)) {
        expect(number[0], matches(RegExp(r'^\d+\.\d{3}$')));
      }
      expect(xml, isNot(contains('-0.000')));
      expect(xml, isNot(contains('\r')));
    }
  });
}
