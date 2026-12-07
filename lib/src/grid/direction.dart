// The four directions on a grid, with turning.
// Search terms: direction, heading, turn left, turn right, compass, N E S W

import 'package:aoc/src/grid/coordinate.dart';

/// Up, right, down or left on a grid where row 0 is at the top.
///
/// Turning walks the list clockwise: `Direction.up.turnRight` is
/// [Direction.right]. Use [offset] where an `OffsetCoordinate` is needed, or
/// keep it in a search state such as `(square, direction)`.
///
/// Use it for:
///
/// * Walking a guard or robot and turning left or right, such as a guard
///   turning right at obstacles (2024 day 6).
/// * Search states that keep the heading, such as a maze where turning
///   costs extra (2024 day 16).
/// * Reading move lists like `^>v<` (2024 day 15) or `R 4` (2022 day 9).
enum Direction {
  /// Toward row 0.
  up(-1, 0),

  /// Toward higher columns.
  right(0, 1),

  /// Toward higher rows.
  down(1, 0),

  /// Toward column 0.
  left(0, -1);

  const Direction(this.rowStep, this.colStep);

  /// Builds a direction from a puzzle symbol: `^ > v <`, `U R D L` or
  /// `N E S W`, in either case.
  ///
  /// Throws an [ArgumentError] for any other symbol.
  factory Direction.fromSymbol(String symbol) =>
      switch (symbol.toUpperCase()) {
        '^' || 'U' || 'N' => up,
        '>' || 'R' || 'E' => right,
        'V' || 'D' || 'S' => down,
        '<' || 'L' || 'W' => left,
        _ => throw ArgumentError.value(symbol, 'symbol', 'not a direction'),
      };

  /// Rows moved by one step: -1, 0 or 1.
  final int rowStep;

  /// Columns moved by one step: -1, 0 or 1.
  final int colStep;

  /// One step in this direction as an [OffsetCoordinate].
  OffsetCoordinate get offset => OffsetCoordinate(row: rowStep, col: colStep);

  /// A quarter turn clockwise.
  Direction get turnRight => values[(index + 1) % 4];

  /// A quarter turn counter-clockwise.
  Direction get turnLeft => values[(index + 3) % 4];

  /// The opposite direction.
  Direction get reverse => values[(index + 2) % 4];

  /// Whether this is [left] or [right].
  bool get isHorizontal => rowStep == 0;

  /// Whether this is [up] or [down].
  bool get isVertical => colStep == 0;

  /// The square [count] steps from [square] in this direction.
  AbsoluteCoordinate moveFrom(AbsoluteCoordinate square, [int count = 1]) =>
      AbsoluteCoordinate(
        row: square.row + rowStep * count,
        col: square.col + colStep * count,
      );
}
