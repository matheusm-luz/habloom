import 'package:habloom/core/ids/id_generator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'id_generator_provider.g.dart';

@Riverpod(keepAlive: true)
IdGenerator idGenerator(Ref ref) => UuidV7IdGenerator();
