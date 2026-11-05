import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/ids/id_generator_provider.dart';
import 'package:habloom/core/settings/app_settings_store.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_settings_providers.g.dart';

@Riverpod(keepAlive: true)
AppSettingsStore appSettingsStore(Ref ref) => AppSettingsStore(
  ref.watch(appDatabaseProvider).appSettingsDao,
  ref.watch(clockProvider),
  ref.watch(idGeneratorProvider),
);
