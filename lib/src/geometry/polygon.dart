// Area and lattice point counts for polygons with whole number corners,
// such as a loop of pipes or a dug out lagoon.
// Search terms: polygon, area, shoelace formula, Pick's theorem, lattice
// points, enclosed tiles, inside the loop, interior, boundary, perimeter,
// trench, lagoon, pipe loop.

import 'package:aoc/src/grid/coordinate.dart';

/// Twice the area enclosed by [vertices], using the shoelace formula.
///
/// The [vertices] are the corners in order around the loop, either way
/// round; the edge from the last corner back to the first is implied.
/// Doubling keeps the answer a whole number: a 1 by 1 square gives `2`.
/// Fewer than 3 corners give `0`.
///
/// Use it for the exact polygon area (shoelace formula) of a loop with
/// whole number corners, such as the lagoon outline in 2023 day 18.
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
///
/// Use it for the polygon area inside a loop (shoelace formula) when the
/// answer is a size rather than a count of enclosed tiles.
double polygonArea(Iterable<Coordinate> vertices) => twiceArea(vertices) / 2;

/// How many grid points lie on the edges of the loop through [vertices],
/// counting each corner once.
///
/// Each edge from `a` to `b` adds the greatest common divisor of its row
/// and column steps, so diagonal edges work too. The rectangle `(0, 0)`,
/// `(0, 3)`, `(2, 3)`, `(2, 0)` has `10` boundary points.
///
/// Use it for counting the lattice points on a polygon's boundary or
/// perimeter, such as the trench dug around the lagoon in 2023 day 18.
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
/// The [vertices] are the corners in order around the loop; for a loop of
/// squares, pass the centres of the corner squares.
///
/// Use it for:
///
/// * counting enclosed tiles inside the loop (Pick's theorem, lattice
///   points), such as 2023 day 10, which asks how many tiles the pipe
///   loop encloses.
/// * the area of a dug out lagoon whose trench also counts, such as
///   2023 day 18, by adding the trench itself:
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
