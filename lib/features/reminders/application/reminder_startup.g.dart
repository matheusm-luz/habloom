// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_startup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Starts the notification plugin in the app: registers the response
/// handlers, (re)creates the channel in the device language and, on a cold
/// start from a notification, handles that tap. The app watches it.

@ProviderFor(reminderStartup)
final reminderStartupProvider = ReminderStartupProvider._();

/// Starts the notification plugin in the app: registers the response
/// handlers, (re)creates the channel in the device language and, on a cold
/// start from a notification, handles that tap. The app watches it.

final class ReminderStartupProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Starts the notification plugin in the app: registers the response
  /// handlers, (re)creates the channel in the device language and, on a cold
  /// start from a notification, handles that tap. The app watches it.
  ReminderStartupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderStartupProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderStartupHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return reminderStartup(ref);
  }
}

String _$reminderStartupHash() => r'4c461676e12e1e50e1e4665df958804715e9caca';
