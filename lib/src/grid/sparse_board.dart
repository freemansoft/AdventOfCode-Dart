// A grid that only stores the squares that matter.
//
// Search terms: sparse grid, sparse board, unbounded, infinite, set of
// points, point set, map of points, hash map, negative coordinates,
// bounding box, bounds, print, render, draw, display.

import 'dart:collection';

import 'package:aoc/src/grid/coordinate.dart';

/// A grid that stores only its interesting squares, in a map from square to
/// value. Every other square is empty.
///
/// Use it instead of a `Board` for a sparse grid: huge and mostly empty,
/// unbounded, or growing in any direction, like a set of points, such as
/// 2023 day 11 (galaxies in an expanding image) or 2022 day 23 (elves
/// spreading out). Rows and columns may be negative.
///
/// ```dart
/// final elves = SparseBoard.fromLines(['.#.', '##.']);
/// elves[const AbsoluteCoordinate(row: -5, col: 9)] = '#';
/// print(elves.render());
/// ```
class SparseBoard<T> {
  /// An empty board.
  SparseBoard();

  /// A board holding every character in [lines] except [empty], with the
  /// first line as row 0 and the first character of each line as col 0.
  ///
  /// Use it to parse a mostly empty map into a set of points, such as 2023
  /// day 11 (galaxies).
  ///
  /// ```dart
  /// final galaxies = SparseBoard.fromLines(input.getPerLine());
  /// galaxies.positionsOf('#'); // every galaxy
  /// ```
  static SparseBoard<String> fromLines(
    Iterable<String> lines, {
    String empty = '.',
  }) {
    final result = SparseBoard<String>();
    var row = 0;
    for (final line in lines) {
      for (var col = 0; col < line.length; col++) {
        final value = line[col];
        if (value != empty) {
          result[AbsoluteCoordinate(row: row, col: col)] = value;
        }
      }
      row++;
    }
    return result;
  }

  final Map<AbsoluteCoordinate, T> _cells = {};

  static AbsoluteCoordinate _key(Coordinate square) =>
      square is AbsoluteCoordinate
      ? square
      : AbsoluteCoordinate(row: square.row, col: square.col);

  /// The value at [square], or `null` when it is empty.
  T? operator [](Coordinate square) => _cells[_key(square)];

  /// Stores [value] at [square], replacing anything already there.
  void operator []=(Coordinate square, T value) => _cells[_key(square)] = value;

  /// Empties [square] and returns the value it held, or `null` if it was
  /// already empty.
  T? remove(Coordinate square) => _cells.remove(_key(square));

  /// Whether [square] holds a value.
  bool containsSquare(Coordinate square) => _cells.containsKey(_key(square));

  /// Every square that holds a value, in the order they were added.
  Iterable<AbsoluteCoordinate> get squares => _cells.keys;

  /// Every square and its value, as a read-only view. It changes when the
  /// board changes.
  Map<AbsoluteCoordinate, T> get cells => UnmodifiableMapView(_cells);

  /// The number of squares that hold a value.
  int get length => _cells.length;

  /// Every square holding [value], in the order they were added.
  Iterable<AbsoluteCoordinate> positionsOf(T value) => _cells.entries
      .where((entry) => entry.value == value)
      .map((entry) => entry.key);

  /// The smallest and largest row and column of any stored square,
  /// inclusive.
  ///
  /// Throws a [StateError] when the board is empty.
  ///
  /// Use it for the bounding box (smallest rectangle) around everything,
  /// such as 2022 day 23 (counting empty ground in that rectangle).
  ///
  /// ```dart
  /// final b = board.bounds;
  /// final area = (b.maxRow - b.minRow + 1) * (b.maxCol - b.minCol + 1);
  /// ```
  ({int minRow, int maxRow, int minCol, int maxCol}) get bounds {
    if (_cells.isEmpty) throw StateError('SparseBoard is empty');
    var minRow = _cells.keys.first.row;
    var maxRow = minRow;
    var minCol = _cells.keys.first.col;
    var maxCol = minCol;
    for (final square in _cells.keys) {
      if (square.row < minRow) minRow = square.row;
      if (square.row > maxRow) maxRow = square.row;
      if (square.col < minCol) minCol = square.col;
      if (square.col > maxCol) maxCol = square.col;
    }
    return (minRow: minRow, maxRow: maxRow, minCol: minCol, maxCol: maxCol);
  }

  /// The squares inside [bounds] as lines of text joined by newlines, with
  /// no newline at the end. Stored values are written with `toString()` and
  /// empty squares as [empty]. An empty board renders as `''`.
  ///
  /// Use it to print or draw the grid for debugging against the example, or
  /// to read letters drawn by dots, such as 2021 day 13 (folding paper).
  ///
  /// ```dart
  /// print(SparseBoard.fromLines(['#..', '..#']).render()); // #..\n..#
  /// ```
  String render({String empty = '.'}) {
    if (_cells.isEmpty) return '';
    final b = bounds;
    final lines = <String>[];
    for (var row = b.minRow; row <= b.maxRow; row++) {
      final line = StringBuffer();
      for (var col = b.minCol; col <= b.maxCol; col++) {
        final value = _cells[AbsoluteCoordinate(row: row, col: col)];
        line.write(value?.toString() ?? empty);
      }
      lines.add(line.toString());
    }
    return lines.join('\n');
  }

  /// A new board with the same squares and values. Changing one board does
  /// not change the other.
  SparseBoard<T> copy() => SparseBoard<T>().._cells.addAll(_cells);

  @override
  String toString() => render();
}
