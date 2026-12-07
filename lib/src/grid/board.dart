// A rectangular grid of values.
// Search terms: grid, 2D map, matrix, maze, cell, neighbors, BFS, Dijkstra

import 'package:aoc/src/grid/coordinate.dart';
import 'package:fs_graphs/fs_graphs.dart';

/// A callback that receives one square of a board.
///
/// Use it with [Board.forEach] and [Board.forPositions] to visit every
/// cell or square of a grid, such as counting or marking squares that
/// meet a rule.
typedef VoidFieldCallback = void Function(AbsoluteCoordinate position);

/// Steps to the 4 squares above, right, below and left, in that order.
const List<(int, int)> _adjacentSteps = [(-1, 0), (0, 1), (1, 0), (0, -1)];

/// Steps to all 8 surrounding squares, clockwise from above.
const List<(int, int)> _neighbourSteps = [
  (-1, 0),
  (-1, 1),
  (0, 1),
  (1, 1),
  (1, 0),
  (1, -1),
  (0, -1),
  (-1, -1),
];

/// A rectangular grid of values of type [T], stored as a list of rows.
///
/// * The data must be in row major order: `field[row][col]`.
/// * Every row must be the same length.
/// * The size cannot change after creation, but values can.
/// * Boards do not have to be square.
///
/// Use it for any puzzle whose input is a 2D grid, map or matrix of
/// characters or digits, such as walking a guard around a map until it
/// leaves (2024 day 6), a word search in a letter grid (2024 day 4) or a
/// shortest path through a maze.
class Board<T> {
  /// Creates a board from rows of values, copying them so later changes to
  /// [field] do not affect the board.
  Board({required List<List<T>> field})
      // Future: Validate all rows are same length
      : assert(field.isNotEmpty, 'Field must not be empty'),
        assert(field[0].isNotEmpty, 'First position must not be empty'),
        // creates a deep copy by value from given field to prevent
        // unwanted side effects in the original board
        board = List<List<T>>.generate(
          field.length,
          (row) => List<T>.generate(field[0].length, (col) => field[row][col]),
        );

  /// A board [width] columns wide and [height] rows tall, every square set
  /// to [fill].
  factory Board.filled({
    required int width,
    required int height,
    required T fill,
  }) {
    final fillField = List<List<T>>.filled(height, List<T>.filled(width, fill));
    return Board<T>(field: fillField);
  }

  /// The squares, as `board[row][col]`.
  final List<List<T>> board;

  /// The number of columns.
  int get boardWidth => board[0].length;

  /// The number of rows.
  int get boardHeight => board.length;

  /// The value at [square]. Same as [getValueAtPosition].
  T operator [](Coordinate square) => board[square.row][square.col];

  /// Sets the value at [square]. Same as [setValueAtPosition].
  void operator []=(Coordinate square, T value) =>
      board[square.row][square.col] = value;

  /// Returns the value at the given position.
  T getValueAtPosition({required Coordinate position}) {
    return board[position.row][position.col];
  }

  /// Returns the value at the given coordinates.
  T getValueAt({required int row, required int col}) =>
      getValueAtPosition(position: AbsoluteCoordinate(row: row, col: col));

  /// Sets the value at the given Position.
  void setValueAtPosition({required Coordinate position, required T value}) {
    board[position.row][position.col] = value;
  }

  /// Sets the value at the given coordinates.
  void setValueAt({required int row, required int col, required T value}) =>
      setValueAtPosition(
        position: AbsoluteCoordinate(row: row, col: col),
        value: value,
      );

  /// Whether [position] is a square on this board.
  bool isOnboard({required Coordinate position}) {
    return position.row >= 0 &&
        position.col >= 0 &&
        position.col < boardWidth &&
        position.row < boardHeight;
  }

  /// Returns the whole row with given row index.
  Iterable<T> getRow(int row) => board[row];

  /// Returns the whole column with given column index.
  Iterable<T> getColumn(int column) => board.map((row) => row[column]);

  /// Returns the minimum value on this board. `T` must be [Comparable].
  T get minValue => _values.reduce((a, b) => _compare(a, b) <= 0 ? a : b);

  /// Returns the maximum value on this board. `T` must be [Comparable].
  T get maxValue => _values.reduce((a, b) => _compare(a, b) >= 0 ? a : b);

  Iterable<T> get _values => board.expand((row) => row);

  static int _compare(Object? a, Object? b) =>
      (a! as Comparable<Object?>).compareTo(b);

  /// Calls [callback] for every square, top to bottom, left to right.
  void forEach(VoidFieldCallback callback) {
    for (var row = 0; row < boardHeight; row++) {
      for (var col = 0; col < boardWidth; col++) {
        callback(AbsoluteCoordinate(row: row, col: col));
      }
    }
  }

  /// Calls [callback] for each of [positions], in order.
  void forPositions(
    Iterable<AbsoluteCoordinate> positions,
    VoidFieldCallback callback,
  ) {
    for (final position in positions) {
      callback(position);
    }
  }

  /// Returns the number of occurrences of given object in this Board.
  int count(T searched) => board
      .expand((element) => element)
      .fold<int>(0, (acc, elem) => elem == searched ? acc + 1 : acc);

  /// Every square holding [searched], top to bottom, left to right.
  ///
  /// Use it to find start points or markers in a grid or maze, such as the
  /// `S` start square or every trailhead `0` on a map (2024 day 10).
  Iterable<AbsoluteCoordinate> positionsOf(T searched) {
    final positions = List<List<AbsoluteCoordinate>>.generate(
      boardHeight,
      (row) => List<AbsoluteCoordinate>.generate(
        boardWidth,
        (col) => board[row][col] == searched
            ? AbsoluteCoordinate(row: row, col: col)
            : const AbsoluteCoordinate(row: -1, col: -1),
      )..removeWhere(
          (coordinate) =>
              coordinate == const AbsoluteCoordinate(row: -1, col: -1),
        ),
    ).expand((i) => i);

    return positions;
  }

  /// The squares one of [steps] away from [target] that are on the board.
  List<AbsoluteCoordinate> _around(
    Coordinate target,
    List<(int, int)> steps,
  ) => [
    for (final (rowStep, colStep) in steps)
      if (_isOnboard(target.row + rowStep, target.col + colStep))
        AbsoluteCoordinate(
          row: target.row + rowStep,
          col: target.col + colStep,
        ),
  ];

  bool _isOnboard(int row, int col) =>
      row >= 0 && col >= 0 && row < boardHeight && col < boardWidth;

  /// The squares directly above, right, below and left of [target] that
  /// are on the board. Diagonal squares are **not** included.
  ///
  /// Use it for flood fills, BFS and regions where only orthogonal
  /// neighbours (neighbors) count, such as basins in a height map
  /// (2021 day 9) or garden plot regions (2024 day 12).
  Iterable<AbsoluteCoordinate> adjacent(Coordinate target) =>
      _around(target, _adjacentSteps);

  /// The squares from [adjacent] that hold [searched].
  /// Diagonal squares are **not** included.
  Iterable<AbsoluteCoordinate> adjacentWhere(Coordinate target, T searched) =>
      _around(
        target,
        _adjacentSteps,
      ).where((square) => this[square] == searched).toList();

  /// All 8 squares around [target] that are on the board, including the
  /// diagonals.
  ///
  /// Use it when diagonal squares count as neighbours (neighbors), such as
  /// numbers touching a symbol (2023 day 3) or octopuses that flash all
  /// eight squares around them (2021 day 11).
  Iterable<AbsoluteCoordinate> neighbours(Coordinate target) =>
      _around(target, _neighbourSteps);

  /// The squares from [neighbours] that hold [searched].
  /// Diagonal squares are included.
  Iterable<AbsoluteCoordinate> neighboursWhere(Coordinate target, T searched) =>
      _around(
        target,
        _neighbourSteps,
      ).where((square) => this[square] == searched).toList();

  /// An `edges` function for `breadthFirstSearch` that moves between
  /// squares on this board.
  ///
  /// A move from one square to the next is allowed when [canMove] returns
  /// true for their two values. Moves go up, down, left and right, plus
  /// diagonally when [diagonals] is true.
  ///
  /// Use it for shortest path (fewest steps) and reachability puzzles, BFS
  /// on a grid or maze, such as climbing at most one higher (2022 day 12)
  /// or trails that rise by exactly 1 each step (2024 day 10).
  ///
  /// ```dart
  /// // Walls are '#'.
  /// final open = board.edges((_, to) => to != '#');
  /// // Climb at most 1 higher.
  /// final climb = heights.edges((from, to) => to - from <= 1);
  /// final result = breadthFirstSearch([start], open, isGoal: (s) => s == end);
  /// ```
  Iterable<AbsoluteCoordinate> Function(AbsoluteCoordinate square) edges(
    bool Function(T from, T to) canMove, {
    bool diagonals = false,
  }) {
    final steps = diagonals ? _neighbourSteps : _adjacentSteps;
    return (square) {
      final here = this[square];
      return _around(
        square,
        steps,
      ).where((next) => canMove(here, this[next]));
    };
  }

  /// A [WeightedEdges] function for `dijkstra` and `aStar` that moves
  /// between squares on this board.
  ///
  /// [cost] gives the cost of moving between two values, or `null` when the
  /// move is not allowed. Costs must not be negative.
  ///
  /// Use it for cheapest or shortest path puzzles (Dijkstra, A*) where each
  /// square has a cost, such as the lowest total risk through a cave
  /// (2021 day 15). When the state also needs a direction, write the edges
  /// function yourself.
  ///
  /// ```dart
  /// // Entering a square costs its value.
  /// final result = dijkstra([start], heat.weightedEdges((_, to) => to));
  /// ```
  WeightedEdges<AbsoluteCoordinate> weightedEdges(
    int? Function(T from, T to) cost, {
    bool diagonals = false,
  }) {
    final steps = diagonals ? _neighbourSteps : _adjacentSteps;
    return (square) sync* {
      final here = this[square];
      for (final next in _around(square, steps)) {
        final stepCost = cost(here, this[next]);
        if (stepCost != null) yield (next, stepCost);
      }
    };
  }

  /// Returns a deep copy by value of this [Board].
  Board<T> copy() {
    final newField = List<List<T>>.generate(
      boardHeight,
      (row) => List<T>.generate(boardWidth, (col) => board[row][col]),
    );
    return Board<T>(field: newField);
  }

  @override
  String toString() {
    final result = StringBuffer();
    for (final row in board) {
      for (final elem in row) {
        result.write(elem.toString());
      }
      result.write('\n');
    }
    return result.toString();
  }

  /// Whether [proposedTarget] is a square on this board. Same as
  /// [isOnboard].
  bool containsPosition(AbsoluteCoordinate proposedTarget) {
    if (proposedTarget.row < 0 ||
        proposedTarget.col < 0 ||
        proposedTarget.row >= boardHeight ||
        proposedTarget.col >= boardWidth) {
      return false;
    }
    return true;
  }

  /// Every value on the board mapped to the squares that hold it.
  ///
  /// Pass [ignoreValue] to leave out a value, such as the `.` used for empty
  /// squares.
  ///
  /// Use it to group markers on a map by type, such as antennas of each
  /// frequency when finding antinodes (2024 day 8).
  Map<T, List<AbsoluteCoordinate>> positionsOfAll({T? ignoreValue}) {
    final locations = <T, List<AbsoluteCoordinate>>{};
    for (var row = 0; row < boardHeight; row++) {
      for (var col = 0; col < boardWidth; col++) {
        // what value is at this location in the board?
        final locationValue = getValueAt(row: row, col: col);
        if (ignoreValue == null || locationValue != ignoreValue) {
          // if no entry already in return map then add the empty collection
          if (!locations.containsKey(locationValue)) {
            locations[locationValue] = <AbsoluteCoordinate>[];
          }
          // add this location to the location list for this value
          locations[locationValue]!.add(AbsoluteCoordinate(row: row, col: col));
        }
      }
    }
    return locations;
  }
}
