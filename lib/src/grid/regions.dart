// Connected groups of squares and their shape.
//
// Search terms: flood fill, floodfill, fill, connected components, regions,
// islands, blobs, groups, area, perimeter, fence, fencing, sides, corners,
// garden, plot, enclosed, inside, outside, neighbours, neighbors.

import 'package:aoc/src/grid/board.dart';
import 'package:aoc/src/grid/coordinate.dart';
import 'package:meta/meta.dart';

/// Every square reachable from [starts] by repeatedly following
/// [neighbours], including the starts themselves.
///
/// [neighbours] can be a board's `edges`, a set lookup, or anything else
/// that lists the squares next to a square.
///
/// Use it for:
///
/// * flood fill to find one connected area (connected component), such as
///   2024 day 12 (one garden plot).
/// * counting squares inside or outside a loop or wall by flood filling
///   from outside, such as 2023 day 10 part 2 (tiles enclosed by the loop).
///
/// ```dart
/// // The garden plot holding (0, 0) on a board.
/// final plot = floodFill([origin], board.edges((a, b) => a == b));
/// // The squares outside a loop, using a set of wall squares.
/// final outside = floodFill([corner], (s) => board.adjacent(s)
///     .where((next) => !walls.contains(next)));
/// ```
Set<AbsoluteCoordinate> floodFill(
  Iterable<AbsoluteCoordinate> starts,
  Iterable<AbsoluteCoordinate> Function(AbsoluteCoordinate square) neighbours,
) {
  final seen = starts.toSet();
  final pending = seen.toList();
  while (pending.isNotEmpty) {
    final square = pending.removeLast();
    for (final next in neighbours(square)) {
      if (seen.add(next)) pending.add(next);
    }
  }
  return seen;
}

/// Steps to the 4 squares above, right, below and left.
const List<(int, int)> _sideSteps = [(-1, 0), (0, 1), (1, 0), (0, -1)];

/// Steps to the 4 diagonal squares.
const List<(int, int)> _cornerSteps = [(-1, -1), (-1, 1), (1, 1), (1, -1)];

bool _has(Set<AbsoluteCoordinate> squares, int row, int col) =>
    squares.contains(AbsoluteCoordinate(row: row, col: col));

/// The number of unit edges between a square in [squares] and a square
/// outside it: the length of fence needed to surround the shape, including
/// fence around any holes.
///
/// Use it for perimeter or fence length, such as 2024 day 12 part 1
/// (fence price as area times perimeter).
///
/// ```dart
/// perimeterOf({AbsoluteCoordinate(row: 0, col: 0)}); // 4
/// ```
int perimeterOf(Set<AbsoluteCoordinate> squares) {
  var count = 0;
  for (final square in squares) {
    for (final (rowStep, colStep) in _sideSteps) {
      if (!_has(squares, square.row + rowStep, square.col + colStep)) count++;
    }
  }
  return count;
}

/// The number of straight sides of the shape made by [squares], counting
/// the sides of any holes too. Each run of fence in one line counts once,
/// however long it is.
///
/// This equals the number of corners. Two squares that touch only at a
/// corner each have their own corner there.
///
/// Use it to count sides or corners of a shape (straight runs of fence),
/// such as 2024 day 12 part 2 (bulk price as area times number of sides).
///
/// ```dart
/// sidesOf({AbsoluteCoordinate(row: 0, col: 0)}); // 4
/// // An L of 3 squares has 6 sides.
/// ```
int sidesOf(Set<AbsoluteCoordinate> squares) {
  var corners = 0;
  for (final square in squares) {
    for (final (rowStep, colStep) in _cornerSteps) {
      final vertical = _has(squares, square.row + rowStep, square.col);
      final horizontal = _has(squares, square.row, square.col + colStep);
      final diagonal = _has(
        squares,
        square.row + rowStep,
        square.col + colStep,
      );
      // An outside corner, or an inside corner of an L.
      if (!vertical && !horizontal) corners++;
      if (vertical && horizontal && !diagonal) corners++;
    }
  }
  return corners;
}

/// A connected group of squares that all hold [value], such as one garden
/// plot.
///
/// Use it to measure each region: area, perimeter (fence) and sides, such
/// as 2024 day 12 (pricing each garden plot).
///
/// ```dart
/// for (final region in board.regions()) {
///   total += region.area * region.perimeter;
/// }
/// ```
@immutable
class Region<T> {
  /// A region of [squares] holding [value].
  const Region({required this.value, required this.squares});

  /// The value every square in the region holds.
  final T value;

  /// The squares in the region.
  final Set<AbsoluteCoordinate> squares;

  /// The number of squares in the region.
  int get area => squares.length;

  /// The length of fence around the region. See [perimeterOf].
  int get perimeter => perimeterOf(squares);

  /// The number of straight sides of the region. See [sidesOf].
  int get sides => sidesOf(squares);

  @override
  String toString() => 'Region($value, area $area)';
}

/// Splits a [Board] into connected groups of equal values.
///
/// Use it for connected components of the same letter, such as 2024 day
/// 12 (fencing every garden plot).
extension BoardRegions<T> on Board<T> {
  /// Every connected group of squares with equal values, joined up, down,
  /// left and right (not diagonally).
  ///
  /// Regions are ordered by their top-left-most square, top to bottom then
  /// left to right. The same value can appear in several regions when its
  /// squares are not connected.
  ///
  /// Use it to list every region (connected component) at once, such as
  /// 2024 day 12 (garden plots, including two plots of the same letter).
  ///
  /// ```dart
  /// // AAB
  /// // CAB   gives regions A (3 squares), B (2) and C (1).
  /// final plots = board.regions();
  /// ```
  List<Region<T>> regions() {
    final sameValue = edges((from, to) => from == to);
    final seen = <AbsoluteCoordinate>{};
    final result = <Region<T>>[];
    for (var row = 0; row < boardHeight; row++) {
      for (var col = 0; col < boardWidth; col++) {
        final square = AbsoluteCoordinate(row: row, col: col);
        if (seen.contains(square)) continue;
        final squares = floodFill([square], sameValue);
        seen.addAll(squares);
        result.add(Region<T>(value: this[square], squares: squares));
      }
    }
    return result;
  }
}
