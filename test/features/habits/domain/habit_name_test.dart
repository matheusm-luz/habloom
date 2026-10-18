import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/habits/domain/habit_name.dart';

void main() {
  test('max length is 60', () {
    expect(HabitName.maxLength, 60);
  });

  test('normalize trims surrounding spaces', () {
    expect(HabitName.normalize('  Ler  '), 'Ler');
    expect(HabitName.normalize('Ler 10 páginas'), 'Ler 10 páginas');
    expect(HabitName.normalize('\tLer\n'), 'Ler');
  });

  group('isValid', () {
    test('blank and only spaces are invalid', () {
      expect(HabitName.isValid(''), isFalse);
      expect(HabitName.isValid('   '), isFalse);
    });

    test('1 and 60 characters are valid', () {
      expect(HabitName.isValid('a'), isTrue);
      expect(HabitName.isValid('a' * 60), isTrue);
    });

    test('61 characters are invalid', () {
      expect(HabitName.isValid('a' * 61), isFalse);
    });

    test('surrounding spaces do not count toward the limit', () {
      expect(HabitName.isValid('  ${'a' * 60}  '), isTrue);
    });
  });
}
