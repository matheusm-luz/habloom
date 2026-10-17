import 'dart:math';

import 'package:uuid/data.dart';
import 'package:uuid/uuid.dart';

/// Creates primary keys for database rows.
abstract interface class IdGenerator {
  /// A new unique id.
  String newId();
}

/// Generates UUIDv7 ids that sort in creation order.
///
/// The `uuid` package fills `rand_a` with random bits, so two ids created in
/// the same millisecond can sort in either order. This generator uses a 12-bit
/// counter in `rand_a` instead (RFC 9562, section 6.2, method 1). The counter
/// is seeded randomly every new millisecond and borrows the next millisecond
/// when it overflows, so ids from one generator always increase.
final class UuidV7IdGenerator implements IdGenerator {
  /// [currentMillis] overrides the Unix epoch time source, for tests.
  new({int Function()? currentMillis, Random? random})
    : _currentMillis = currentMillis ?? _systemMillis,
      _random = random ?? Random.secure();

  static const _uuid = Uuid();
  static const _maxCounter = 0xFFF;

  final int Function() _currentMillis;
  final Random _random;
  int _lastMillis = -1;
  int _counter = 0;

  static int _systemMillis() => DateTime.timestamp().millisecondsSinceEpoch;

  @override
  String newId() {
    final now = _currentMillis();
    if (now > _lastMillis) {
      _lastMillis = now;
      // Leftmost bit zero leaves room for at least 2048 ids per millisecond.
      _counter = _random.nextInt(0x800);
    } else if (_counter < _maxCounter) {
      _counter++;
    } else {
      _lastMillis++;
      _counter = 0;
    }

    final randomBytes = [
      // rand_a: the version nibble is overwritten by the uuid package.
      _counter >> 8,
      _counter & 0xFF,
      for (var i = 0; i < 8; i++) _random.nextInt(256),
    ];
    return _uuid.v7(config: V7Options(_lastMillis, randomBytes));
  }
}
