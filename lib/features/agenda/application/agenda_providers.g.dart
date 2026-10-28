// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agenda_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The shown month and selected date. Opens on the current month with today
/// selected. It does not know the browsable range: the screen checks
/// [AgendaPage.canShowPrevious] / [AgendaPage.canShowNext] and the page
/// clamps the month.

@ProviderFor(AgendaViewController)
final agendaViewControllerProvider = AgendaViewControllerProvider._();

/// The shown month and selected date. Opens on the current month with today
/// selected. It does not know the browsable range: the screen checks
/// [AgendaPage.canShowPrevious] / [AgendaPage.canShowNext] and the page
/// clamps the month.
final class AgendaViewControllerProvider
    extends $NotifierProvider<AgendaViewController, AgendaView> {
  /// The shown month and selected date. Opens on the current month with today
  /// selected. It does not know the browsable range: the screen checks
  /// [AgendaPage.canShowPrevious] / [AgendaPage.canShowNext] and the page
  /// clamps the month.
  AgendaViewControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'agendaViewControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$agendaViewControllerHash();

  @$internal
  @override
  AgendaViewController create() => AgendaViewController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AgendaView value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AgendaView>(value),
    );
  }
}

String _$agendaViewControllerHash() =>
    r'5fb6c88045fa065cc0ff587f803b6fcb84202188';

/// The shown month and selected date. Opens on the current month with today
/// selected. It does not know the browsable range: the screen checks
/// [AgendaPage.canShowPrevious] / [AgendaPage.canShowNext] and the page
/// clamps the month.

abstract class _$AgendaViewController extends $Notifier<AgendaView> {
  AgendaView build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AgendaView, AgendaView>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AgendaView, AgendaView>,
              AgendaView,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The Agenda page for the current view. Re-evaluated when habits,
/// check-ins, the date or the view change; while it refreshes, the previous
/// value stays available.

@ProviderFor(agendaPage)
final agendaPageProvider = AgendaPageProvider._();

/// The Agenda page for the current view. Re-evaluated when habits,
/// check-ins, the date or the view change; while it refreshes, the previous
/// value stays available.

final class AgendaPageProvider
    extends
        $FunctionalProvider<
          AsyncValue<AgendaPage>,
          AgendaPage,
          FutureOr<AgendaPage>
        >
    with $FutureModifier<AgendaPage>, $FutureProvider<AgendaPage> {
  /// The Agenda page for the current view. Re-evaluated when habits,
  /// check-ins, the date or the view change; while it refreshes, the previous
  /// value stays available.
  AgendaPageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'agendaPageProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$agendaPageHash();

  @$internal
  @override
  $FutureProviderElement<AgendaPage> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<AgendaPage> create(Ref ref) {
    return agendaPage(ref);
  }
}

String _$agendaPageHash() => r'12d78ad69a5e8118e86742eef94a86949d2d20d6';
