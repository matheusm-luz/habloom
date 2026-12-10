import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/application/check_in_repository_provider.dart';
import 'package:habloom/features/checkins/domain/check_in.dart';
import 'package:habloom/features/checkins/domain/completed_dates.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'check_ins_providers.g.dart';

/// The live check-ins of every habit.
///
/// Kept alive: the reminder sync (kept alive) follows the check-ins for the
/// whole session, so they never go idle anyway.
@Riverpod(keepAlive: true)
Stream<List<CheckIn>> checkIns(Ref ref) =>
    ref.watch(checkInRepositoryProvider).watchAll();

/// The completed dates of each habit, keyed by habit id. Kept alive, like
/// [checkIns].
@Riverpod(keepAlive: true)
Future<Map<String, Set<LocalDate>>> completedDates(Ref ref) async =>
    completedDatesByHabit(await ref.watch(checkInsProvider.future));
