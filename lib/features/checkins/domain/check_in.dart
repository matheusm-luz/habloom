import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:habloom/core/time/local_date.dart';

part 'check_in.freezed.dart';

/// A record that a habit was completed on a local [date].
///
/// Timestamps are UTC instants. [completedAt] is the instant of the latest
/// tap and is kept for auditing only; streaks use [date].
@freezed
abstract class CheckIn with _$CheckIn {
  const factory({
    required String id,
    required String habitId,
    required LocalDate date,
    required DateTime completedAt,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CheckIn;
}
