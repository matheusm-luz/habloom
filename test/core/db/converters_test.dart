import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/converters.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';

void main() {
  group('UtcMillisConverter', () {
    const converter = UtcMillisConverter();

    test('round-trips a UTC instant', () {
      final instant = DateTime.utc(2026, 10, 15, 12, 30, 45, 123);
      expect(converter.fromSql(converter.toSql(instant)), instant);
    });

    test('stores epoch millis', () {
      expect(converter.toSql(DateTime.utc(1970, 1, 1, 0, 0, 1)), 1000);
      expect(converter.fromSql(1000), DateTime.utc(1970, 1, 1, 0, 0, 1));
    });

    test('stores a local DateTime as UTC and reads it back as UTC', () {
      final local = DateTime(2026, 10, 15, 9, 15);
      final stored = converter.toSql(local);
      final read = converter.fromSql(stored);

      expect(stored, local.toUtc().millisecondsSinceEpoch);
      expect(read.isUtc, isTrue);
      expect(read.isAtSameMomentAs(local), isTrue);
    });

    test('keeps millisecond precision and drops microseconds', () {
      final instant = DateTime.utc(2026, 10, 15, 12, 0, 0, 999, 500);
      final read = converter.fromSql(converter.toSql(instant));
      expect(read.millisecond, 999);
      expect(read.microsecond, 0);
    });
  });

  group('LocalDateConverter', () {
    const converter = LocalDateConverter();

    test('round-trips a date', () {
      final date = LocalDate(2026, 10, 15);
      expect(converter.fromSql(converter.toSql(date)), date);
    });

    test('stores zero-padded yyyy-MM-dd', () {
      expect(converter.toSql(LocalDate(2026, 1, 5)), '2026-01-05');
      expect(converter.toSql(LocalDate(987, 12, 31)), '0987-12-31');
    });

    test('throws on malformed text', () {
      expect(() => converter.fromSql('2026-1-5'), throwsFormatException);
    });
  });

  group('LocalTimeConverter', () {
    const converter = LocalTimeConverter();

    test('maps HH:mm text to a time and back', () {
      expect(converter.fromSql('07:30'), const LocalTime(7, 30));
      expect(converter.toSql(const LocalTime(7, 30)), '07:30');
      expect(converter.toSql(const LocalTime(0, 5)), '00:05');
    });

    test('maps null to null in a nullable column', () {
      const nullable = NullAwareTypeConverter.wrap(converter);
      expect(nullable.fromSql(null), isNull);
      expect(nullable.toSql(null), isNull);
    });

    test('throws on malformed text', () {
      expect(() => converter.fromSql('7:30'), throwsFormatException);
    });
  });
}
