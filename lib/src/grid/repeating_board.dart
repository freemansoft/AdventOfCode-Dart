// A board tiled forever in every direction.
//
// Search terms: infinite grid, infinite map, repeating, repeats, tiled,
// tiling, wrap around, wraparound, torus, toroidal, modulo, periodic, BFS.

import 'package:aoc/src/grid/board.dart';
import 'package:aoc/src/grid/coordinate.dart';
import 'package:aoc/src/grid/direction.dart';

/// Treats a [Board] as if copies of it were laid edge to edge forever in
/// every direction, for puzzles whose map "repeats infinitely".
///
/// Squares off the board, including negative rows and columns, map back to
/// the matching square on the board.
///
/// Use it for:
///
/// * walking a map that wraps around sideways (modulo the width), such as
///   2020 day 3 (counting trees hit on a toboggan slope).
/// * searching an infinite grid tiled in every direction, such as 2023 day
///   21 part 2 (garden plots reachable in a huge number of steps).
extension RepeatingBoard<T> on Board<T> {
  /// The square on this board that [square] lands on when the board repeats
  /// forever. Works for negative rows and columns.
  ///
  /// Use it to wrap around (modulo the size) a position that has walked
  /// off the map, such as 2020 day 3 (trees on a slope).
  ///
  /// ```dart
  /// // On a 3 by 3 board:
  /// board.wrap(AbsoluteCoordinate(row: -1, col: 4)); // row 2, col 1
  /// ```
  AbsoluteCoordinate wrap(Coordinate square) => AbsoluteCoordinate(
    row: square.row % boardHeight,
    col: square.col % boardWidth,
  );

  /// The value at [square] when the board repeats forever.
  ///
  /// Use it to read an infinite or tiled map at any position without bounds
  /// checks, such as 2020 day 3 (whether a tree is at each step).
  ///
  /// ```dart
  /// // On a 3 by 3 board, the value at row 2, col 1:
  /// board.valueWrapped(AbsoluteCoordinate(row: -1, col: 4));
  /// ```
  T valueWrapped(Coordinate square) => this[wrap(square)];

  /// An `edges` function for `breadthFirstSearch` on the repeating board.
  ///
  /// Like `Board.edges`, but squares are never off the board: moves go up,
  /// right, down and left to any square, and the returned squares keep
  /// their real (possibly negative or large) position. A move is allowed
  /// when [canMove] returns true for the two values.
  ///
  /// Searches on a repeating board never run out of squares, so pass
  /// `maxDistance` or `isGoal`.
  ///
  /// Use it for BFS (breadth-first search) on an infinite tiled grid, such
  /// as 2023 day 21 part 2 (garden plots reachable as the map repeats).
  ///
  /// ```dart
  /// final open = garden.repeatingEdges((_, to) => to != '#');
  /// final result = breadthFirstSearch([start], open, maxDistance: 64);
  /// // Squares reachable in exactly 64 steps.
  /// final count = result.distances.values.where((d) => d.isEven).length;
  /// ```
  Iterable<AbsoluteCoordinate> Function(AbsoluteCoordinate square)
  repeatingEdges(bool Function(T from, T to) canMove) {
    return (square) {
      final here = valueWrapped(square);
      return Direction.values
          .map((direction) => direction.moveFrom(square))
          .where((next) => canMove(here, valueWrapped(next)));
    };
  }
}
