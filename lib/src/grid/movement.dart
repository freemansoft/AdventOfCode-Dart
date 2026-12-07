// Moves between squares: where something is and which way it is heading.
// Search terms: walk, move, step, guard, robot, heading, direction, wrap, torus

import 'package:aoc/src/grid/coordinate.dart';
import 'package:meta/meta.dart';

/// A move into or out of a square: a [from] and a [to], each either an
/// [AbsoluteCoordinate] or an [OffsetCoordinate].
///
/// Direction matters: swapping [from] and [to] gives a different transition.
///
/// Use it to record moves where the heading matters, such as detecting a
/// loop when a guard reaches the same square facing the same direction
/// twice (2024 day 6).
@immutable
class Transition<IT extends Coordinate, OT extends Coordinate> {
  /// A move from [from] to [to].
  const Transition({required this.from, required this.to});

  /// Where the move starts, as a square or as a step.
  final IT from;

  /// Where the move ends, as a square or as a step.
  final OT to;

  @override
  bool operator ==(Object other) =>
      other is Transition<IT, OT> &&
      other.runtimeType == runtimeType &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() {
    return '{ "from": $from , "to": $to}';
  }
}

/// Arriving at square [to] from the direction [from].
///
/// `from: (-1, -2), to: (3, 4)` means the move came from square (2, 2).
///
/// Use it to decide what happens on entering a square, such as a beam or
/// laser meeting a mirror or splitter (2023 day 16).
class OffsetInboundTransition
    extends Transition<OffsetCoordinate, AbsoluteCoordinate> {
  /// Arriving at [to] from direction [from].
  const OffsetInboundTransition({required super.from, required super.to});
  @override
  String toString() {
    return '{ "relative": $from , "into": $to}';
  }
}

/// Standing on square [from] and heading in direction [to].
///
/// `from: (3, 4), to: (-1, -2)` ends on square (2, 2) after one move.
///
/// Use it to track something walking a grid and its heading, such as a
/// guard (2024 day 6) or a robot.
class OffsetOutboundTransition
    extends Transition<AbsoluteCoordinate, OffsetCoordinate> {
  /// On square [from], heading in direction [to].
  const OffsetOutboundTransition({required super.from, required super.to});

  /// Moves [count] steps in the current direction, keeping the direction.
  ///
  /// When [wrapWidth] or [wrapHeight] is greater than 0, moving off one edge
  /// comes back on the opposite edge, as on a torus.
  ///
  /// Use it to jump several steps at once, such as robots that wrap around
  /// to the opposite edge of their space (2024 day 14).
  OffsetOutboundTransition moveBy(
    int count, {
    int wrapWidth = 0,
    int wrapHeight = 0,
  }) {
    var newRow = from.row + count * to.row;
    var newCol = from.col + count * to.col;
    if (wrapWidth > 0) {
      if (newCol < 0) {
        newCol = newCol + ((newCol.abs() ~/ wrapWidth) * wrapWidth) + wrapWidth;
      }
      if (newCol >= wrapWidth) newCol = newCol % wrapWidth;
    }
    if (wrapHeight > 0) {
      if (newRow < 0) {
        newRow =
            newRow + ((newRow.abs() ~/ wrapHeight) * wrapHeight) + wrapHeight;
      }
      if (newRow >= wrapHeight) newRow = newRow % wrapHeight;
    }

    return OffsetOutboundTransition(
      from: AbsoluteCoordinate(
        row: newRow,
        col: newCol,
      ),
      to: to,
    );
  }

  @override
  String toString() {
    return '{ "from": $from , "relative": $to}';
  }
}
