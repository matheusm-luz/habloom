import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/ids/id_generator_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/features/habits/data/drift_habit_repository.dart';
import 'package:habloom/features/habits/domain/habit_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'habit_repository_provider.g.dart';

@Riverpod(keepAlive: true)
HabitRepository habitRepository(Ref ref) => DriftHabitRepository(
  ref.watch(appDatabaseProvider).habitsDao,
  ref.watch(clockProvider),
  ref.watch(idGeneratorProvider),
);
