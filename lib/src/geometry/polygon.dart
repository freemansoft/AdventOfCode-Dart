// Area and lattice point counts for polygons with whole number corners,
// such as a loop of pipes or a dug out lagoon.

import 'package:aoc/src/grid/coordinate.dart';

/// Twice the area enclosed by [vertices], using the shoelace formula.
///
/// The [vertices] are the corners in order around the loop, either way
/// round; the edge from the last corner back to the first is implied.
/// Doubling keeps the answer a whole number: a 1 by 1 square gives `2`.
/// Fewer than 3 corners give `0`.
int twiceArea(Iterable<Coordinate> vertices) {
  final corners = vertices.toList(growable: false);
  var sum = 0;
  for (var i = 0; i < corners.length; i++) {
    final a = corners[i];
    final b = corners[(i + 1) % corners.length];
    sum += a.row * b.col - b.row * a.col;
  }
  return sum.abs();
}

/// The area enclosed by [vertices], measured from corner point to corner
/// point.
///
/// For the corners `(0, 0)`, `(0, 3)`, `(2, 3)`, `(2, 0)` this is `6.0`. Use
/// [twiceArea] to stay with whole numbers, or [interiorPoints] and
/// [boundaryPoints] to count grid squares.
double polygonArea(Iterable<Coordinate> vertices) => twiceArea(vertices) / 2;

/// How many grid points lie on the edges of the loop through [vertices],
/// counting each corner once.
///
/// Each edge from `a` to `b` adds the greatest common divisor of its row
/// and column steps, so diagonal edges work too. The rectangle `(0, 0)`,
/// `(0, 3)`, `(2, 3)`, `(2, 0)` has `10` boundary points.
int boundaryPoints(Iterable<Coordinate> vertices) {
  final corners = vertices.toList(growable: false);
  if (corners.length < 2) return corners.length;
  var count = 0;
  for (var i = 0; i < corners.length; i++) {
    final a = corners[i];
    final b = corners[(i + 1) % corners.length];
    count += (b.row - a.row).abs().gcd((b.col - a.col).abs());
  }
  return count;
}

/// How many grid points lie strictly inside the loop through [vertices],
/// using Pick's theorem: `I = A - B / 2 + 1`.
///
/// The [vertices] are the corners in order around the loop. For a loop of
/// squares, such as the pipe loop in 2023 day 10, pass the centres of the
/// corner squares: this gives the squares enclosed by the loop.
///
/// For a dug out trench whose squares also count, such as the lagoon in
/// 2023 day 18, add the trench itself:
///
/// ```dart
/// final lagoon = interiorPoints(corners) + boundaryPoints(corners);
/// ```
int interiorPoints(Iterable<Coordinate> vertices) {
  final corners = vertices.toList(growable: false);
  final doubled = twiceArea(corners);
  if (doubled == 0) return 0;
  return (doubled - boundaryPoints(corners)) ~/ 2 + 1;
}
