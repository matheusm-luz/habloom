import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/ids/id_generator.dart';

void main() {
  final uuidV7 = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  group('UuidV7IdGenerator', () {
    final generator = UuidV7IdGenerator();

    test('produces lowercase UUIDv7 strings', () {
      final id = generator.newId();
      expect(id, matches(uuidV7));
      expect(id[14], '7');
    });

    test('produces 1000 unique ids', () {
      final ids = {for (var i = 0; i < 1000; i++) generator.newId()};
      expect(ids, hasLength(1000));
    });

    test('ids generated later sort after earlier ones', () {
      final ids = [for (var i = 0; i < 1000; i++) generator.newId()];
      expect([...ids]..sort(), ids);
    });

    test('stays ordered past counter overflow within one millisecond', () {
      final frozen = UuidV7IdGenerator(currentMillis: () => 1760518800000);
      final ids = [for (var i = 0; i < 5000; i++) frozen.newId()];
      expect(ids.every(uuidV7.hasMatch), isTrue);
      expect(ids.toSet(), hasLength(5000));
      expect([...ids]..sort(), ids);
    });

    test('stays ordered when the clock goes backwards', () {
      var millis = 1760518800000;
      final generator = UuidV7IdGenerator(currentMillis: () => millis);
      final first = generator.newId();
      millis -= 1000;
      final second = generator.newId();
      expect(second.compareTo(first), greaterThan(0));
    });
  });
}
