// Points and boxes in 3D space, such as falling bricks or lava cubes.
// Search terms: 3D, xyz, point, coordinate, cube, voxel, surface area,
// flood fill, Manhattan distance, brick, box, cuboid, overlap,
// intersection, volume, falling, stacking, gravity.

import 'dart:math' as math;

import 'package:meta/meta.dart';

/// A point in 3D space with whole number [x], [y] and [z].
///
/// Use it for:
///
/// * 3D cubes or voxels: surface area, neighbours and flood fill, such as
///   the lava droplet in 2022 day 18.
/// * 3D Manhattan distance between xyz points, such as the nanobots in
///   2018 day 23.
///
/// Points are equal when all three values match, so they work as `Set`
/// members and `Map` keys:
///
/// ```dart
/// final cubes = {for (final l in lines) Point3.parse(l)};
/// final faces = cubes
///     .expand((c) => c.neighbours)
///     .where((n) => !cubes.contains(n))
///     .length;
/// ```
@immutable
class Point3 {
  /// The point at [x], [y], [z].
  const Point3(this.x, this.y, this.z);

  /// Reads a point written as `x,y,z`, such as `'1,2,3'`. Spaces around the
  /// numbers are ignored.
  ///
  /// Throws a [FormatException] unless there are exactly three whole
  /// numbers.
  factory Point3.parse(String text) {
    final parts = text.split(',');
    if (parts.length != 3) {
      throw FormatException('Expected x,y,z', text);
    }
    return Point3(
      int.parse(parts[0].trim()),
      int.parse(parts[1].trim()),
      int.parse(parts[2].trim()),
    );
  }

  /// The point at 0, 0, 0.
  static const origin = Point3(0, 0, 0);

  /// The first value.
  final int x;

  /// The second value.
  final int y;

  /// The third value; "up" in puzzles with falling bricks.
  final int z;

  /// Adds the values one by one: `Point3(1, 2, 3) + Point3(1, 1, 1)` is
  /// `Point3(2, 3, 4)`.
  Point3 operator +(Point3 other) =>
      Point3(x + other.x, y + other.y, z + other.z);

  /// Subtracts the values one by one, giving the step from [other] to this
  /// point.
  Point3 operator -(Point3 other) =>
      Point3(x - other.x, y - other.y, z - other.z);

  /// Multiplies every value by [factor]: `Point3(1, 0, -2) * 3` is
  /// `Point3(3, 0, -6)`.
  Point3 operator *(int factor) => Point3(x * factor, y * factor, z * factor);

  /// The number of single steps along the axes from this point to [other]:
  /// the sum of the differences in x, y and z.
  int manhattanDistanceTo(Point3 other) =>
      (x - other.x).abs() + (y - other.y).abs() + (z - other.z).abs();

  /// The 6 points one step away along an axis: the cubes sharing a face
  /// with this one.
  Iterable<Point3> get neighbours sync* {
    yield Point3(x - 1, y, z);
    yield Point3(x + 1, y, z);
    yield Point3(x, y - 1, z);
    yield Point3(x, y + 1, z);
    yield Point3(x, y, z - 1);
    yield Point3(x, y, z + 1);
  }

  @override
  bool operator ==(Object other) =>
      other is Point3 && other.x == x && other.y == y && other.z == z;

  @override
  int get hashCode => Object.hash(x, y, z);

  /// The point as `x,y,z`, the form [Point3.parse] reads.
  @override
  String toString() => '$x,$y,$z';
}

/// A box of whole number points from [min] to [max], both included, such
/// as a brick in 2023 day 22.
///
/// `Box3(Point3(1, 0, 1), Point3(1, 2, 1))` holds the 3 points
/// `1,0,1`, `1,1,1` and `1,2,1`. A single point is a box whose corners are
/// the same.
///
/// Use it for:
///
/// * falling and stacking bricks, such as 2023 day 22, which asks which
///   bricks can be removed safely.
/// * box or cuboid overlap, intersection and volume, such as switching
///   cubes on and off in 2021 day 22.
@immutable
class Box3 {
  /// The box between two opposite corners [a] and [b], in either order.
  ///
  /// The corners are sorted per axis, so [min] is never above [max].
  Box3(Point3 a, Point3 b)
    : min = Point3(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z)),
      max = Point3(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z));

  /// Reads a box written as two corners joined by `~`, such as
  /// `'1,0,1~1,2,1'`.
  ///
  /// Throws a [FormatException] when the text is not in that form.
  factory Box3.parse(String text) {
    final corners = text.split('~');
    if (corners.length != 2) {
      throw FormatException('Expected x,y,z~x,y,z', text);
    }
    return Box3(Point3.parse(corners[0]), Point3.parse(corners[1]));
  }

  const Box3._(this.min, this.max);

  /// The corner with the smallest x, y and z.
  final Point3 min;

  /// The corner with the largest x, y and z.
  final Point3 max;

  /// Whether [point] is inside this box or on its surface.
  bool contains(Point3 point) =>
      point.x >= min.x &&
      point.x <= max.x &&
      point.y >= min.y &&
      point.y <= max.y &&
      point.z >= min.z &&
      point.z <= max.z;

  /// Whether this box and [other] share at least one point.
  bool overlaps(Box3 other) =>
      min.x <= other.max.x &&
      other.min.x <= max.x &&
      min.y <= other.max.y &&
      other.min.y <= max.y &&
      min.z <= other.max.z &&
      other.min.z <= max.z;

  /// The box of points in both this box and [other], or `null` when they
  /// do not overlap.
  Box3? intersection(Box3 other) {
    if (!overlaps(other)) return null;
    return Box3._(
      Point3(
        math.max(min.x, other.min.x),
        math.max(min.y, other.min.y),
        math.max(min.z, other.min.z),
      ),
      Point3(
        math.min(max.x, other.max.x),
        math.min(max.y, other.max.y),
        math.min(max.z, other.max.z),
      ),
    );
  }

  /// How many points the box holds: `1` for a single point.
  int get volume =>
      (max.x - min.x + 1) * (max.y - min.y + 1) * (max.z - min.z + 1);

  /// The same box moved by [offset]: `brick.shift(Point3(0, 0, -1))` drops
  /// it one step.
  Box3 shift(Point3 offset) => Box3._(min + offset, max + offset);

  /// Every point in the box, x changing slowest and z fastest.
  Iterable<Point3> get points sync* {
    for (var x = min.x; x <= max.x; x++) {
      for (var y = min.y; y <= max.y; y++) {
        for (var z = min.z; z <= max.z; z++) {
          yield Point3(x, y, z);
        }
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Box3 && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  /// The box as `min~max`, the form [Box3.parse] reads.
  @override
  String toString() => '$min~$max';
}
