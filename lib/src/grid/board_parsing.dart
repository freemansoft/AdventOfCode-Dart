// Building boards straight from lines of puzzle input.
// Search terms: parse grid, parse map, read grid, grid of characters, char
// grid, character map, digit grid, height map, 2D map, matrix, board from
// input, lines to grid.

import 'package:aoc/src/grid/board.dart';

/// A board with one square per character of [lines], row 0 first.
///
/// ```dart
/// final maze = boardFromLines(['#.#', '..#']);
/// maze.boardWidth; // 3
/// ```
///
/// Throws a [FormatException] when there are no lines, a line is empty, or
/// the lines differ in length, since a `Board` must be rectangular.
///
/// Use it for parsing any 2D map, maze or grid of characters: a guard's map
/// (2024 day 6), a word search (2024 day 4) or pipes (2023 day 10).
Board<String> boardFromLines(Iterable<String> lines) =>
    Board(field: _rows(lines, (line) => line.split('')));

/// A board of the single digits in [lines], row 0 first.
///
/// Characters that are not digits become [unparsableValue], or throw a
/// [FormatException] when it is not given. Throws a [FormatException] for
/// the same shape problems as [boardFromLines].
///
/// Use it for parsing digit grids such as height maps (2021 day 9, 2024
/// day 10), risk levels (2021 day 15) or tree heights (2022 day 8).
Board<int> digitBoardFromLines(
  Iterable<String> lines, {
  int? unparsableValue,
}) => Board(
  field: _rows(
    lines,
    (line) => [
      for (final char in line.split(''))
        int.tryParse(char) ??
            unparsableValue ??
            (throw FormatException('Not a digit', char)),
    ],
  ),
);

List<List<T>> _rows<T>(
  Iterable<String> lines,
  List<T> Function(String line) cells,
) {
  final rows = [for (final line in lines) cells(line)];
  if (rows.isEmpty || rows.first.isEmpty) {
    throw const FormatException('A board needs at least one character');
  }
  for (var row = 0; row < rows.length; row++) {
    if (rows[row].length != rows.first.length) {
      throw FormatException(
        'Row $row has ${rows[row].length} squares but row 0 has '
        '${rows.first.length}; every row must be the same length',
      );
    }
  }
  return rows;
}
