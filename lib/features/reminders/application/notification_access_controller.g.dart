// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_access_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notification permission as the habit form shows it. Read again when
/// the app returns to the foreground, e.g. from the system settings (AC15).
///
/// Kept alive: the onboarding controller (kept alive) follows it, so it
/// lives for the whole session anyway.

@ProviderFor(NotificationAccessController)
final notificationAccessControllerProvider =
    NotificationAccessControllerProvider._();

/// The notification permission as the habit form shows it. Read again when
/// the app returns to the foreground, e.g. from the system settings (AC15).
///
/// Kept alive: the onboarding controller (kept alive) follows it, so it
/// lives for the whole session anyway.
final class NotificationAccessControllerProvider
    extends
        $AsyncNotifierProvider<
          NotificationAccessController,
          NotificationAccess
        > {
  /// The notification permission as the habit form shows it. Read again when
  /// the app returns to the foreground, e.g. from the system settings (AC15).
  ///
  /// Kept alive: the onboarding controller (kept alive) follows it, so it
  /// lives for the whole session anyway.
  NotificationAccessControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationAccessControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationAccessControllerHash();

  @$internal
  @override
  NotificationAccessController create() => NotificationAccessController();
}

String _$notificationAccessControllerHash() =>
    r'382d76441c053a2b51d1743aea6ee96272eb28e3';

/// The notification permission as the habit form shows it. Read again when
/// the app returns to the foreground, e.g. from the system settings (AC15).
///
/// Kept alive: the onboarding controller (kept alive) follows it, so it
/// lives for the whole session anyway.

abstract class _$NotificationAccessController
    extends $AsyncNotifier<NotificationAccess> {
  FutureOr<NotificationAccess> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<NotificationAccess>, NotificationAccess>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NotificationAccess>, NotificationAccess>,
              AsyncValue<NotificationAccess>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
