import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/domain/reorder.dart';

void main() {
  List<String> split(String ids) => ids.split(',');

  // `to` follows `SliverReorderableList.onReorder`: when moving down it is
  // one past the target slot (the index before the item is removed).
  final cases =
      <({String full, String visible, int from, int to, String want})>[
        // A,B,C all visible.
        (full: 'A,B,C', visible: 'A,B,C', from: 2, to: 0, want: 'C,A,B'),
        (full: 'A,B,C', visible: 'A,B,C', from: 0, to: 3, want: 'B,C,A'),
        (full: 'A,B,C', visible: 'A,B,C', from: 0, to: 2, want: 'B,A,C'),
        // X hidden between A and B.
        (full: 'A,X,B', visible: 'A,B', from: 1, to: 0, want: 'B,A,X'),
        (full: 'A,X,B', visible: 'A,B', from: 0, to: 2, want: 'X,B,A'),
        // Move to the end of the visible habits.
        (
          full: 'A,B,X,C,Y',
          visible: 'A,B,C',
          from: 0,
          to: 3,
          want: 'B,X,C,A,Y',
        ),
        // Same index (both conventions for "no move") leaves it unchanged.
        (full: 'A,X,B', visible: 'A,B', from: 1, to: 1, want: 'A,X,B'),
        (full: 'A,X,B', visible: 'A,B', from: 1, to: 2, want: 'A,X,B'),
        (full: 'A,X,B', visible: 'A,B', from: 0, to: 0, want: 'A,X,B'),
        // Several hidden habits (other-day X, Y and archived Z, W).
        (
          full: 'Z,A,X,B,Y,C,W',
          visible: 'A,B,C',
          from: 2,
          to: 0,
          want: 'Z,C,A,X,B,Y,W',
        ),
        // A dropped between B and C lands right above C, so after Y.
        (
          full: 'Z,A,X,B,Y,C,W',
          visible: 'A,B,C',
          from: 0,
          to: 2,
          want: 'Z,X,B,Y,A,C,W',
        ),
        (
          full: 'Z,A,X,B,Y,C,W',
          visible: 'A,B,C',
          from: 1,
          to: 3,
          want: 'Z,A,X,Y,C,B,W',
        ),
        // A single visible habit cannot move.
        (full: 'X,A,Y', visible: 'A', from: 0, to: 1, want: 'X,A,Y'),
      ];

  for (final c in cases) {
    test('${c.full} (visible ${c.visible}) ${c.from} -> ${c.to}', () {
      final full = split(c.full);
      final visible = split(c.visible);
      final result = reorderWithinVisible(
        fullOrder: full,
        visibleOrder: visible,
        from: c.from,
        to: c.to,
      );

      expect(result, split(c.want));
      // A permutation of the full order.
      expect(result.toSet(), full.toSet());
      expect(result, hasLength(full.length));
      // Hidden habits keep their relative order.
      final hidden = full.where((id) => !visible.contains(id)).toList();
      expect(result.where(hidden.contains).toList(), hidden);
    });
  }

  test('does not modify its inputs', () {
    final full = split('A,X,B');
    final visible = split('A,B');
    reorderWithinVisible(
      fullOrder: full,
      visibleOrder: visible,
      from: 1,
      to: 0,
    );
    expect(full, split('A,X,B'));
    expect(visible, split('A,B'));
  });

  test('throws on an out-of-range index', () {
    expect(
      () => reorderWithinVisible(
        fullOrder: split('A,B'),
        visibleOrder: split('A,B'),
        from: 2,
        to: 0,
      ),
      throwsRangeError,
    );
    expect(
      () => reorderWithinVisible(
        fullOrder: split('A,B'),
        visibleOrder: split('A,B'),
        from: 0,
        to: 3,
      ),
      throwsRangeError,
    );
  });

  test('throws when a visible id is not in the full order', () {
    expect(
      () => reorderWithinVisible(
        fullOrder: split('A,B'),
        visibleOrder: split('A,C'),
        from: 1,
        to: 0,
      ),
      throwsArgumentError,
    );
  });
}
