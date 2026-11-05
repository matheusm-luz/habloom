// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs export and import, one operation at a time (spec 007).
///
/// Kept alive so an operation that outlives the screen still resets the
/// state to [BackupBusy.idle] when it ends.

@ProviderFor(BackupController)
final backupControllerProvider = BackupControllerProvider._();

/// Runs export and import, one operation at a time (spec 007).
///
/// Kept alive so an operation that outlives the screen still resets the
/// state to [BackupBusy.idle] when it ends.
final class BackupControllerProvider
    extends $NotifierProvider<BackupController, BackupBusy> {
  /// Runs export and import, one operation at a time (spec 007).
  ///
  /// Kept alive so an operation that outlives the screen still resets the
  /// state to [BackupBusy.idle] when it ends.
  BackupControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupControllerHash();

  @$internal
  @override
  BackupController create() => BackupController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupBusy value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupBusy>(value),
    );
  }
}

String _$backupControllerHash() => r'80a751185b1b44a89b3335160ade610e47fc409f';

/// Runs export and import, one operation at a time (spec 007).
///
/// Kept alive so an operation that outlives the screen still resets the
/// state to [BackupBusy.idle] when it ends.

abstract class _$BackupController extends $Notifier<BackupBusy> {
  BackupBusy build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BackupBusy, BackupBusy>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BackupBusy, BackupBusy>,
              BackupBusy,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
