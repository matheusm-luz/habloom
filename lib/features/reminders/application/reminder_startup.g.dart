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
///
/// Resolves to whether a notification launched the app, so the launch route
/// never shows the onboarding then (spec 008).

@ProviderFor(reminderStartup)
final reminderStartupProvider = ReminderStartupProvider._();

/// Starts the notification plugin in the app: registers the response
/// handlers, (re)creates the channel in the device language and, on a cold
/// start from a notification, handles that tap. The app watches it.
///
/// Resolves to whether a notification launched the app, so the launch route
/// never shows the onboarding then (spec 008).

final class ReminderStartupProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Starts the notification plugin in the app: registers the response
  /// handlers, (re)creates the channel in the device language and, on a cold
  /// start from a notification, handles that tap. The app watches it.
  ///
  /// Resolves to whether a notification launched the app, so the launch route
  /// never shows the onboarding then (spec 008).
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
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return reminderStartup(ref);
  }
}

String _$reminderStartupHash() => r'a18aff7e5d07d21d86b1e97854734ae922eed6a2';
