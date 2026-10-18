/// The new overall order after the user moves a habit inside the visible
/// list (today's "Seus hábitos").
///
/// [fullOrder] has every non-deleted habit id in order; [visibleOrder] is the
/// subset shown, in the same relative order. [from] is the moved habit's
/// index in [visibleOrder]. [to] follows `SliverReorderableList.onReorder`:
/// it is the slot index *before* the habit is removed, so when moving down it
/// is one past the habit's final index (moving index 0 below index 1 gives
/// `to == 2`), and `to == visibleOrder.length` means "at the end".
///
/// The moved habit lands right above the visible habit it was dropped on, or
/// right below the last visible habit when dropped at the end. Hidden habits
/// keep their order relative to each other. Returns a new list; the inputs
/// are not changed.
List<String> reorderWithinVisible({
  required List<String> fullOrder,
  required List<String> visibleOrder,
  required int from,
  required int to,
}) {
  RangeError.checkValidIndex(from, visibleOrder, 'from');
  RangeError.checkValueInInterval(to, 0, visibleOrder.length, 'to');
  for (final id in visibleOrder) {
    if (!fullOrder.contains(id)) {
      throw ArgumentError.value(id, 'visibleOrder', 'Not in fullOrder');
    }
  }

  final target = to > from ? to - 1 : to;
  if (target == from) return List.of(fullOrder);

  final moved = visibleOrder[from];
  final newVisible = List.of(visibleOrder)
    ..removeAt(from)
    ..insert(target, moved);
  final result = List.of(fullOrder)..remove(moved);

  if (target < newVisible.length - 1) {
    final below = newVisible[target + 1];
    result.insert(result.indexOf(below), moved);
  } else {
    final above = newVisible[target - 1];
    result.insert(result.indexOf(above) + 1, moved);
  }
  return result;
}
