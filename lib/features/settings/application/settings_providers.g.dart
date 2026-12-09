// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where the installed version comes from. Tests override it.

@ProviderFor(appInfoSource)
final appInfoSourceProvider = AppInfoSourceProvider._();

/// Where the installed version comes from. Tests override it.

final class AppInfoSourceProvider
    extends $FunctionalProvider<AppInfoSource, AppInfoSource, AppInfoSource>
    with $Provider<AppInfoSource> {
  /// Where the installed version comes from. Tests override it.
  AppInfoSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appInfoSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appInfoSourceHash();

  @$internal
  @override
  $ProviderElement<AppInfoSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppInfoSource create(Ref ref) {
    return appInfoSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppInfoSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppInfoSource>(value),
    );
  }
}

String _$appInfoSourceHash() => r'33233fdb5a9c88f98df494205cdb496363eda621';

/// The installed version name and code, read once per app run. A failure is
/// final (no retry): About then hides the version line.

@ProviderFor(appVersion)
final appVersionProvider = AppVersionProvider._();

/// The installed version name and code, read once per app run. A failure is
/// final (no retry): About then hides the version line.

final class AppVersionProvider
    extends
        $FunctionalProvider<
          AsyncValue<AppVersion>,
          AppVersion,
          FutureOr<AppVersion>
        >
    with $FutureModifier<AppVersion>, $FutureProvider<AppVersion> {
  /// The installed version name and code, read once per app run. A failure is
  /// final (no retry): About then hides the version line.
  AppVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'appVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appVersionHash();

  @$internal
  @override
  $FutureProviderElement<AppVersion> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<AppVersion> create(Ref ref) {
    return appVersion(ref);
  }
}

String _$appVersionHash() => r'7526e7b1e84d7d2122635285c1d32db2da623247';

/// Opens web links in the browser. Tests override it.

@ProviderFor(linkOpener)
final linkOpenerProvider = LinkOpenerProvider._();

/// Opens web links in the browser. Tests override it.

final class LinkOpenerProvider
    extends $FunctionalProvider<LinkOpener, LinkOpener, LinkOpener>
    with $Provider<LinkOpener> {
  /// Opens web links in the browser. Tests override it.
  LinkOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'linkOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$linkOpenerHash();

  @$internal
  @override
  $ProviderElement<LinkOpener> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LinkOpener create(Ref ref) {
    return linkOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LinkOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LinkOpener>(value),
    );
  }
}

String _$linkOpenerHash() => r'd7e42507017738a2c1c876ae8e7d0a65f34a3312';

/// Opens the privacy policy in the user's language.

@ProviderFor(privacyPolicyLauncher)
final privacyPolicyLauncherProvider = PrivacyPolicyLauncherProvider._();

/// Opens the privacy policy in the user's language.

final class PrivacyPolicyLauncherProvider
    extends
        $FunctionalProvider<
          PrivacyPolicyLauncher,
          PrivacyPolicyLauncher,
          PrivacyPolicyLauncher
        >
    with $Provider<PrivacyPolicyLauncher> {
  /// Opens the privacy policy in the user's language.
  PrivacyPolicyLauncherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'privacyPolicyLauncherProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$privacyPolicyLauncherHash();

  @$internal
  @override
  $ProviderElement<PrivacyPolicyLauncher> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PrivacyPolicyLauncher create(Ref ref) {
    return privacyPolicyLauncher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrivacyPolicyLauncher value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrivacyPolicyLauncher>(value),
    );
  }
}

String _$privacyPolicyLauncherHash() =>
    r'261334610359b560e71168b4944b0a9feafa06f4';
