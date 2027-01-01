/// The rows and columns of the 3x3 grid, in the order they are checked.
const List<List<int>> _golfLines = [
  [0, 1, 2], // Row 1
  [3, 4, 5], // Row 2
  [6, 7, 8], // Row 3
  [0, 3, 6], // Column 1
  [1, 4, 7], // Column 2
  [2, 5, 8], // Column 3
];

/// Finds the cards of a 9 Cards grid that score zero.
///
/// [ranks] lists the grid row by row. Three cards of the same rank in a row
/// or a column form a set. Pass null for a card that can't be part of a set:
/// a Joker, or a card that is hidden or wasn't read. A line that runs past
/// the end of [ranks] is skipped.
///
/// Each card belongs to at most one set. Rows are checked before columns, so
/// a card claimed by a row can't complete a column.
List<bool> findGolfSets(List<Object?> ranks) {
  final List<bool> isInSet = List<bool>.filled(ranks.length, false);
  for (final List<int> line in _golfLines) {
    if (line.last >= ranks.length) {
      continue;
    }
    final Object? rank = ranks[line.first];
    if (rank != null &&
        line.every((int index) => ranks[index] == rank && !isInSet[index])) {
      for (final int index in line) {
        isInSet[index] = true;
      }
    }
  }
  return isInSet;
}
