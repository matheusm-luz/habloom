// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where encoding, parsing and merge planning run: another isolate, so a
/// multi-megabyte backup never blocks the UI. Tests run them inline.

@ProviderFor(backupRunner)
final backupRunnerProvider = BackupRunnerProvider._();

/// Where encoding, parsing and merge planning run: another isolate, so a
/// multi-megabyte backup never blocks the UI. Tests run them inline.

final class BackupRunnerProvider
    extends
        $FunctionalProvider<
          BackgroundRunner,
          BackgroundRunner,
          BackgroundRunner
        >
    with $Provider<BackgroundRunner> {
  /// Where encoding, parsing and merge planning run: another isolate, so a
  /// multi-megabyte backup never blocks the UI. Tests run them inline.
  BackupRunnerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupRunnerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupRunnerHash();

  @$internal
  @override
  $ProviderElement<BackgroundRunner> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackgroundRunner create(Ref ref) {
    return backupRunner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackgroundRunner value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackgroundRunner>(value),
    );
  }
}

String _$backupRunnerHash() => r'6068ac612addca4b9ccdcfff22411fb10dd6f169';

/// Full-row access to habits and check-ins for export and import.

@ProviderFor(backupStore)
final backupStoreProvider = BackupStoreProvider._();

/// Full-row access to habits and check-ins for export and import.

final class BackupStoreProvider
    extends $FunctionalProvider<BackupStore, BackupStore, BackupStore>
    with $Provider<BackupStore> {
  /// Full-row access to habits and check-ins for export and import.
  BackupStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupStoreHash();

  @$internal
  @override
  $ProviderElement<BackupStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackupStore create(Ref ref) {
    return backupStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupStore>(value),
    );
  }
}

String _$backupStoreHash() => r'8446ca861f35abb11622d2b54cfda5e26d8915ab';

/// The system file pickers. Tests override it with a `FakeBackupFiles`.

@ProviderFor(backupFiles)
final backupFilesProvider = BackupFilesProvider._();

/// The system file pickers. Tests override it with a `FakeBackupFiles`.

final class BackupFilesProvider
    extends $FunctionalProvider<BackupFiles, BackupFiles, BackupFiles>
    with $Provider<BackupFiles> {
  /// The system file pickers. Tests override it with a `FakeBackupFiles`.
  BackupFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupFilesHash();

  @$internal
  @override
  $ProviderElement<BackupFiles> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackupFiles create(Ref ref) {
    return backupFiles(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupFiles value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupFiles>(value),
    );
  }
}

String _$backupFilesHash() => r'2e1a7a18281da27b48ce9b1c7273ea160aa102fb';

/// The instant of the last successful export (UTC), or `null` before any
/// export or if the stored value is malformed.

@ProviderFor(lastExport)
final lastExportProvider = LastExportProvider._();

/// The instant of the last successful export (UTC), or `null` before any
/// export or if the stored value is malformed.

final class LastExportProvider
    extends
        $FunctionalProvider<AsyncValue<DateTime?>, DateTime?, Stream<DateTime?>>
    with $FutureModifier<DateTime?>, $StreamProvider<DateTime?> {
  /// The instant of the last successful export (UTC), or `null` before any
  /// export or if the stored value is malformed.
  LastExportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastExportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastExportHash();

  @$internal
  @override
  $StreamProviderElement<DateTime?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DateTime?> create(Ref ref) {
    return lastExport(ref);
  }
}

String _$lastExportHash() => r'6e4700b2aacb27c13a1b4e69caeb325c41e1e18f';
