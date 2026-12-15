class SelectionUtils {
  const SelectionUtils._();

  static Set<String> toggleItem(Set<String> currentSelection, String id) {
    final Set<String> updated = Set<String>.from(currentSelection);

    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }

    return updated;
  }

  static Set<String> toggleAll(
    Set<String> currentSelection,
    Set<String> targetIds,
  ) {
    if (targetIds.isEmpty) {
      return currentSelection;
    }

    final Set<String> updated = Set<String>.from(currentSelection);
    final bool allSelected = targetIds.every(updated.contains);

    if (allSelected) {
      updated.removeAll(targetIds);
    } else {
      updated.addAll(targetIds);
    }

    return updated;
  }

  static bool areAllSelectedMatching<T>({
    required List<T> items,
    required Set<String> selectedIds,
    required String Function(T item) idSelector,
    required bool Function(T item) predicate,
  }) {
    if (selectedIds.isEmpty) {
      return false;
    }

    return items
        .where((T item) => selectedIds.contains(idSelector(item)))
        .every(predicate);
  }
}
