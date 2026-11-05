// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'launch_destination.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Decides once, at start, whether the app opens Today or the onboarding,
/// and stores what that implies: `done` for a device that already has data,
/// `inProgress(welcome)` when the flow starts.

@ProviderFor(launchDestination)
final launchDestinationProvider = LaunchDestinationProvider._();

/// Decides once, at start, whether the app opens Today or the onboarding,
/// and stores what that implies: `done` for a device that already has data,
/// `inProgress(welcome)` when the flow starts.

final class LaunchDestinationProvider
    extends
        $FunctionalProvider<
          AsyncValue<LaunchDestination>,
          LaunchDestination,
          FutureOr<LaunchDestination>
        >
    with
        $FutureModifier<LaunchDestination>,
        $FutureProvider<LaunchDestination> {
  /// Decides once, at start, whether the app opens Today or the onboarding,
  /// and stores what that implies: `done` for a device that already has data,
  /// `inProgress(welcome)` when the flow starts.
  LaunchDestinationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'launchDestinationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$launchDestinationHash();

  @$internal
  @override
  $FutureProviderElement<LaunchDestination> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LaunchDestination> create(Ref ref) {
    return launchDestination(ref);
  }
}

String _$launchDestinationHash() => r'221b8dc61d01978fe7d29d040267b11e665a54b7';
