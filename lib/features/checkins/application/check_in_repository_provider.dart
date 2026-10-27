import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/ids/id_generator_provider.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/features/checkins/data/drift_check_in_repository.dart';
import 'package:habloom/features/checkins/domain/check_in_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'check_in_repository_provider.g.dart';

@Riverpod(keepAlive: true)
CheckInRepository checkInRepository(Ref ref) => DriftCheckInRepository(
  ref.watch(appDatabaseProvider).checkInsDao,
  ref.watch(clockProvider),
  ref.watch(idGeneratorProvider),
);
