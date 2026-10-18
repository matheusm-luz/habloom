import 'package:drift/drift.dart';
import 'package:habloom/core/time/local_date.dart';

/// Stores a [DateTime] as UTC epoch milliseconds (INTEGER), as the data
/// model requires. Drift's own `DateTimeColumn` stores seconds.
///
/// Values are read back as UTC. Microseconds are dropped.
final class UtcMillisConverter extends TypeConverter<DateTime, int> {
  const new();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}

/// Stores a [LocalDate] as ISO `yyyy-MM-dd` text.
final class LocalDateConverter extends TypeConverter<LocalDate, String> {
  const new();

  @override
  LocalDate fromSql(String fromDb) => LocalDate.parse(fromDb);

  @override
  String toSql(LocalDate value) => value.toIsoString();
}
