import 'package:users/models/checklist_item.dart';

/// Pure view logic for P4-5 checklist reordering, extracted so the up/down
/// arithmetic is unit-testable without widgets.
class ChecklistReorder {
  ChecklistReorder._();

  /// The PATCH needed to move `items[index]` by [delta] rows (-1 up, +1
  /// down): the moved item takes its neighbour's server `position` and the
  /// backend re-ranks around it. Returns null when the move would fall off
  /// either end (callers hide/disable those menu entries).
  static ({String itemId, int newPosition})? move(
    List<ChecklistItem> items,
    int index,
    int delta,
  ) {
    if (delta == 0) return null;
    final target = index + delta;
    if (index < 0 || index >= items.length) return null;
    if (target < 0 || target >= items.length) return null;
    return (itemId: items[index].id, newPosition: items[target].position);
  }
}
