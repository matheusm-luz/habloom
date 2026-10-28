import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/today_provider.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/agenda/domain/agenda_page.dart';
// The Agenda shows habits and check-ins; reading other features'
// `application/` is allowed (AGENTS.md rule 4).
import 'package:habloom/features/checkins/application/check_ins_providers.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:meta/meta.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'agenda_providers.g.dart';

/// What the Agenda shows: a month and the selected date in it, if any.
@immutable
final class AgendaView {
  const new({required this.month, required this.selected});

  final YearMonth month;
  final LocalDate? selected;

  @override
  bool operator ==(Object other) =>
      other is AgendaView && other.month == month && other.selected == selected;

  @override
  int get hashCode => Object.hash(month, selected);

  @override
  String toString() => 'AgendaView($month, $selected)';
}

/// The shown month and selected date. Opens on the current month with today
/// selected. It does not know the browsable range: the screen checks
/// [AgendaPage.canShowPrevious] / [AgendaPage.canShowNext] and the page
/// clamps the month.
@riverpod
class AgendaViewController extends _$AgendaViewController {
  @override
  AgendaView build() {
    final today = ref.read(clockProvider).today();
    return AgendaView(month: YearMonth.of(today), selected: today);
  }

  void showPreviousMonth() => show(state.month.plusMonths(-1));

  void showNextMonth() => show(state.month.plusMonths(1));

  /// Selects [date], future dates included, and shows its month.
  void select(LocalDate date) =>
      state = AgendaView(month: YearMonth.of(date), selected: date);

  /// Shows [month], selecting today if it is the current month (the clock is
  /// read at call time), else nothing. The screen steps from the page's
  /// (clamped) month with it, so a stale view month never needs extra taps.
  void show(YearMonth month) {
    final today = ref.read(clockProvider).today();
    state = AgendaView(
      month: month,
      selected: month.contains(today) ? today : null,
    );
  }
}

/// The Agenda page for the current view. Re-evaluated when habits,
/// check-ins, the date or the view change; while it refreshes, the previous
/// value stays available.
@riverpod
Future<AgendaPage> agendaPage(Ref ref) async {
  final view = ref.watch(agendaViewControllerProvider);
  final habits = await ref.watch(habitsProvider.future);
  final completed = await ref.watch(completedDatesProvider.future);
  final today = await ref.watch(todayProvider.future);
  return AgendaPage.from(
    habits: habits,
    completedDates: completed,
    today: today,
    month: view.month,
    selected: view.selected,
  );
}
