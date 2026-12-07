// Turning and mirroring whole boards.

import 'package:aoc/src/grid/board.dart';

/// New boards made by turning or mirroring a [Board].
///
/// Each method returns a new board and leaves this one unchanged. They work
/// on boards of any shape; turning or transposing a 2 row by 3 column board
/// gives a 3 row by 2 column board.
///
/// Useful for mirror puzzles, where a column search is a row search on the
/// transposed board, and for tilting in four directions by always tilting
/// up and turning the board in between.
extension BoardTransforms<T> on Board<T> {
  /// A new board with rows and columns swapped: the value at
  /// `(row, col)` moves to `(col, row)`.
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
