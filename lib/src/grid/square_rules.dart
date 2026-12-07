// Rules for squares that redirect movement, such as mirrors and splitters.
// Search terms: mirror, beam, laser, light, splitter, reflect, deflect, bounce

import 'package:aoc/src/grid/coordinate.dart';
import 'package:meta/meta.dart';

/// One way into a square and every way out for that entry.
///
/// Use it inside [SquareTransitionDefs] to describe one entry of a mirror
/// or splitter, such as the beam and laser squares of 2023 day 16.
@immutable
class EntryExitsTransitionDef {
  /// Entering from direction [from] leaves through each of [to].
  const EntryExitsTransitionDef({
    required this.type,
    required this.from,
    required this.to,
  });

  /// A label used only for logging and debugging.
  final String type;

  /// The direction the move comes in from.
  final OffsetCoordinate from;

  /// Every direction the move can leave by. A splitter has more than one.
  final List<OffsetCoordinate> to;

  @override
  String toString() {
    return '{"from": $from , "to": $to}';
  }
}

/// How a kind of square redirects movement: for each way in, the ways out.
///
/// For example a `/` mirror turns a beam arriving from the left upward.
/// Build one per symbol on the board and look moves up by symbol.
///
/// Use it for beams, lasers or paths bent by mirrors and splitters, such as
/// counting the squares a light beam energizes (2023 day 16).
class SquareTransitionDefs {
  /// The rules for squares showing [symbol].
  const SquareTransitionDefs({required this.symbol, required this.allDefs});

  /// The character on the board these rules apply to.
  final String symbol;

  /// One entry per direction a move can arrive from.
  final List<EntryExitsTransitionDef> allDefs;

  @override
  String toString() {
    return '"$symbol" $allDefs';
  }
}
