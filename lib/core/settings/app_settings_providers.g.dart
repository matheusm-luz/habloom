// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appSettingsStore)
final appSettingsStoreProvider = AppSettingsStoreProvider._();

final class AppSettingsStoreProvider
    extends
        $FunctionalProvider<
          AppSettingsStore,
          AppSettingsStore,
          AppSettingsStore
        >
    with $Provider<AppSettingsStore> {
  AppSettingsStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appSettingsStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appSettingsStoreHash();

  @$internal
  @override
  $ProviderElement<AppSettingsStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppSettingsStore create(Ref ref) {
    return appSettingsStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppSettingsStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppSettingsStore>(value),
    );
  }
}

String _$appSettingsStoreHash() => r'32664d121cd6ad533ed5d5c1c0ff88dc8dfb0714';
