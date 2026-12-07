// Helpers for boards of integers.
// Search terms: digit grid, int matrix, height map, heightmap, numbers, parse

import 'package:aoc/src/grid/board.dart';

/// Helpers for a [Board] of `int` values.
///
/// Use it for grids or matrices of digits, such as height maps
/// (2021 day 9, 2024 day 10), risk levels (2021 day 15) or octopus energy
/// (2021 day 11).
extension IntegerBoard on Board<int> {
  /// Adds 1 to the value at [row], [col].
  dynamic increment({required int row, required int col}) =>
      setValueAt(row: row, col: col, value: getValueAt(row: row, col: col) + 1);

  /// Builds a board from lines of single digits, such as `"123\n456"`.
  ///
  /// Characters that are not digits become [unparsableValue]; without it
  /// they throw a [FormatException]. Call as `IntegerBoard.fromString(...)`.
  ///
  /// Use it to parse a digit grid puzzle input, such as a topographic map of
  /// heights 0 to 9 (2024 day 10).
  static Board<int> fromString(String string, {int? unparsableValue}) {
    final lines = string
        .split('\n')
        .map(
          (line) => line
              .trim()
              .split('')
              .map(
                (e) => int.tryParse(e) != null
                    ? int.parse(e)
                    : (unparsableValue ?? int.parse(e)),
              )
              .toList(),
        )
        .toList();
    return Board(field: lines);
  }
}
