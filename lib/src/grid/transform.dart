// Turning and mirroring whole boards.
//
// Search terms: rotate, rotation, turn, transpose, flip, mirror, reflect,
// reflection, symmetry, orientation, tilt, 90 degrees, clockwise,
// anticlockwise, counterclockwise, grid, matrix.

import 'package:aoc/src/grid/board.dart';

/// New boards made by turning or mirroring a [Board].
///
/// Each method returns a new board and leaves this one unchanged. They work
/// on boards of any shape; turning or transposing a 2 row by 3 column board
/// gives a 3 row by 2 column board.
///
/// Use it for:
///
/// * finding a mirror line (reflection, symmetry) by comparing columns as
///   rows on the transposed grid, such as 2023 day 13 (ash and rocks).
/// * tilting in four directions by always tilting up and rotating the grid
///   in between, such as 2023 day 14 (spin cycles of rolling rocks).
/// * matching tiles or patterns in any orientation (rotate, flip, mirror),
///   such as 2020 day 20 (image tiles) or 2017 day 21 (enhancement rules).
extension BoardTransforms<T> on Board<T> {
  /// A new board with rows and columns swapped: the value at
  /// `(row, col)` moves to `(col, row)`.
  ///
  /// Use it to transpose a grid so a column search becomes a row search,
  /// such as 2023 day 13 (finding a vertical mirror line with row code).
  ///
  /// ```dart
  /// // abc      ad
  /// // def  ->  be
  /// //          cf
  /// final columns = board.transposed();
  /// ```
  Board<T> transposed() =>
      _build(boardWidth, boardHeight, (row, col) => board[col][row]);

  /// A new board turned a quarter turn clockwise. The left column becomes
  /// the top row.
  ///
  /// Use it to rotate a grid 90 degrees so code for one direction works for
  /// all four, such as 2023 day 14 (tilt north, west, south, east), or to
  /// try every orientation, such as 2020 day 20 (image tiles).
  ///
  /// ```dart
  /// // abc      da
  /// // def  ->  eb
  /// //          fc
  /// final turned = board.rotatedClockwise();
  /// ```
  Board<T> rotatedClockwise() => _build(
    boardWidth,
    boardHeight,
    (row, col) => board[boardHeight - 1 - col][row],
  );

  /// A new board turned a quarter turn counter-clockwise. The right column
  /// becomes the top row.
  ///
  /// Use it to rotate a grid 90 degrees anticlockwise, undoing
  /// [rotatedClockwise], or to try every orientation, such as 2020 day 20
  /// (assembling image tiles).
  ///
  /// ```dart
  /// // abc      cf
  /// // def  ->  be
  /// //          ad
  /// final turned = board.rotatedCounterClockwise();
  /// ```
  Board<T> rotatedCounterClockwise() => _build(
    boardWidth,
    boardHeight,
    (row, col) => board[col][boardWidth - 1 - row],
  );

  /// A new board mirrored left to right, so each row is reversed.
  ///
  /// Use it to flip or mirror a grid horizontally, and with the rotations
  /// to try all 8 orientations, such as 2020 day 20 (image tiles) or 2017
  /// day 21 (enhancement rules that match a flipped or rotated pattern).
  ///
  /// ```dart
  /// // abc  ->  cba
  /// // def      fed
  /// final mirrored = board.flippedLeftRight();
  /// ```
  Board<T> flippedLeftRight() => _build(
    boardHeight,
    boardWidth,
    (row, col) => board[row][boardWidth - 1 - col],
  );

  /// A new board mirrored top to bottom, so the row order is reversed.
  ///
  /// Use it to flip or mirror a grid vertically, and with the rotations to
  /// try all 8 orientations, such as 2020 day 20 (assembling image tiles).
  ///
  /// ```dart
  /// // abc  ->  def
  /// // def      abc
  /// final mirrored = board.flippedUpDown();
  /// ```
  Board<T> flippedUpDown() => _build(
    boardHeight,
    boardWidth,
    (row, col) => board[boardHeight - 1 - row][col],
  );

  Board<T> _build(int height, int width, T Function(int row, int col) at) =>
      Board<T>(
        field: List<List<T>>.generate(
          height,
          (row) => List<T>.generate(width, (col) => at(row, col)),
        ),
      );
}
