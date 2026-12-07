// Exact fractions and equation solving, for puzzles where doubles round
// the answer wrong, such as hailstone paths or claw machines.
// Search terms: fraction, rational, exact, BigInt, no rounding, linear
// equations, system of equations, Gaussian elimination, Cramer's rule,
// simultaneous equations, line intersection, trajectory, hailstone, claw
// machine.

import 'dart:math' as math;

import 'package:meta/meta.dart';

/// A fraction kept exactly, with [BigInt] parts so values far beyond `int`
/// stay exact.
///
/// Fractions are always stored in lowest terms with a positive
/// [denominator], so equal values compare equal:
/// `Fraction.fromInt(2, -4) == Fraction.fromInt(-1, 2)`.
///
/// ```dart
/// final third = Fraction.fromInt(1, 3);
/// (third + third + third).toInt(); // 1, with no rounding
/// ```
///
/// Use it for exact rational arithmetic on BigInt values where doubles
/// would round wrong, such as the hailstone positions in 2023 day 24.
@immutable
class Fraction implements Comparable<Fraction> {
  /// The fraction [numerator] / [denominator], reduced to lowest terms.
  ///
  /// [denominator] defaults to 1. Throws an [ArgumentError] when it is 0.
  factory Fraction(BigInt numerator, [BigInt? denominator]) {
    var den = denominator ?? BigInt.one;
    if (den == BigInt.zero) {
      throw ArgumentError.value(denominator, 'denominator', 'must not be 0');
    }
    var num = numerator;
    if (den.isNegative) {
      num = -num;
      den = -den;
    }
    final divisor = num.gcd(den);
    if (divisor > BigInt.one) {
      num = num ~/ divisor;
      den = den ~/ divisor;
    }
    return Fraction._(num, den);
  }

  /// The fraction [numerator] / [denominator] from plain `int`s:
  /// `Fraction.fromInt(3, 4)` is `3/4` and `Fraction.fromInt(5)` is `5`.
  ///
  /// Throws an [ArgumentError] when [denominator] is 0.
  factory Fraction.fromInt(int numerator, [int denominator = 1]) =>
      Fraction(BigInt.from(numerator), BigInt.from(denominator));

  const Fraction._(this.numerator, this.denominator);

  /// The fraction 0.
  static final Fraction zero = Fraction._(BigInt.zero, BigInt.one);

  /// The fraction 1.
  static final Fraction one = Fraction._(BigInt.one, BigInt.one);

  /// The top part, carrying the sign.
  final BigInt numerator;

  /// The bottom part, always positive.
  final BigInt denominator;

  /// The sum of this and [other].
  Fraction operator +(Fraction other) => Fraction(
    numerator * other.denominator + other.numerator * denominator,
    denominator * other.denominator,
  );

  /// This minus [other].
  Fraction operator -(Fraction other) => Fraction(
    numerator * other.denominator - other.numerator * denominator,
    denominator * other.denominator,
  );

  /// The product of this and [other].
  Fraction operator *(Fraction other) =>
      Fraction(numerator * other.numerator, denominator * other.denominator);

  /// This divided by [other]. Throws an [ArgumentError] when [other] is 0.
  Fraction operator /(Fraction other) {
    if (other.isZero) {
      throw ArgumentError.value(other, 'other', 'cannot divide by 0');
    }
    return Fraction(
      numerator * other.denominator,
      denominator * other.numerator,
    );
  }

  /// The same size with the opposite sign.
  Fraction operator -() => Fraction._(-numerator, denominator);

  /// Whether this is 0.
  bool get isZero => numerator == BigInt.zero;

  /// Whether this is a whole number, such as `6/3` but not `7/3`.
  bool get isInteger => denominator == BigInt.one;

  /// This whole number as an `int`.
  ///
  /// Throws a [StateError] when this is not a whole number, or is too big
  /// for an `int`; check [isInteger] first when a fraction is possible.
  int toInt() {
    if (!isInteger) throw StateError('$this is not a whole number');
    if (!numerator.isValidInt) throw StateError('$this does not fit an int');
    return numerator.toInt();
  }

  /// This whole number as a [BigInt].
  ///
  /// Throws a [StateError] when this is not a whole number.
  BigInt toBigInt() {
    if (!isInteger) throw StateError('$this is not a whole number');
    return numerator;
  }

  /// The nearest `double`, for printing or rough comparisons:
  /// `Fraction.fromInt(43, 3).toDouble()` is about `14.333`.
  double toDouble() {
    // Shift huge parts down first so neither turns into infinity.
    final bits = math.max(numerator.bitLength, denominator.bitLength);
    final excess = bits - 900;
    if (excess <= 0) return numerator.toDouble() / denominator.toDouble();
    final num = numerator.abs() >> excess;
    final den = denominator >> excess;
    if (den == BigInt.zero) {
      return numerator.isNegative ? double.negativeInfinity : double.infinity;
    }
    final value = num.toDouble() / den.toDouble();
    return numerator.isNegative ? -value : value;
  }

  /// Orders fractions from smallest to largest by value.
  @override
  int compareTo(Fraction other) =>
      (numerator * other.denominator).compareTo(other.numerator * denominator);

  /// Whether this is smaller than [other].
  bool operator <(Fraction other) => compareTo(other) < 0;

  /// Whether this is smaller than or equal to [other].
  bool operator <=(Fraction other) => compareTo(other) <= 0;

  /// Whether this is larger than [other].
  bool operator >(Fraction other) => compareTo(other) > 0;

  /// Whether this is larger than or equal to [other].
  bool operator >=(Fraction other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is Fraction &&
      other.numerator == numerator &&
      other.denominator == denominator;

  @override
  int get hashCode => Object.hash(numerator, denominator);

  /// The fraction as `3/4`, or just `5` for a whole number.
  @override
  String toString() => isInteger ? '$numerator' : '$numerator/$denominator';
}

/// Solves n equations in n unknowns exactly, or returns `null` when there
/// is no single answer.
///
/// Each row of [augmented] holds one equation's n coefficients followed by
/// its right hand side. For a claw machine where `94a + 22b = 8400` and
/// `34a + 67b = 5400`:
///
/// ```dart
/// solveLinearInts([
///   [94, 22, 8400],
///   [34, 67, 5400],
/// ]); // [80, 40]
/// ```
///
/// The answers are fractions; check `isInteger` when only whole answers
/// count. Returns `null` when the equations contradict each other or do not
/// pin down every unknown. The caller's lists are not changed. Throws an
/// [ArgumentError] when a row does not have n + 1 values.
///
/// Use it for:
///
/// * a system of linear equations (Gaussian elimination), such as the
///   button presses for each claw machine in 2024 day 13.
/// * solving for an unknown starting point and velocity, such as the rock
///   thrown through every hailstone in 2023 day 24 part 2.
List<Fraction>? solveLinearSystem(List<List<Fraction>> augmented) {
  final n = augmented.length;
  for (final row in augmented) {
    if (row.length != n + 1) {
      throw ArgumentError.value(
        augmented,
        'augmented',
        'each of the $n rows needs ${n + 1} values',
      );
    }
  }
  final rows = [for (final row in augmented) List<Fraction>.of(row)];
  for (var col = 0; col < n; col++) {
    final pivot = _firstNonZero(rows, col);
    if (pivot == null) return null;
    if (pivot != col) {
      final swap = rows[pivot];
      rows[pivot] = rows[col];
      rows[col] = swap;
    }
    final pivotRow = rows[col];
    final scale = pivotRow[col];
    for (var k = col; k <= n; k++) {
      pivotRow[k] = pivotRow[k] / scale;
    }
    for (var r = 0; r < n; r++) {
      if (r == col || rows[r][col].isZero) continue;
      final factor = rows[r][col];
      for (var k = col; k <= n; k++) {
        rows[r][k] = rows[r][k] - factor * pivotRow[k];
      }
    }
  }
  return [for (final row in rows) row[n]];
}

int? _firstNonZero(List<List<Fraction>> rows, int col) {
  for (var r = col; r < rows.length; r++) {
    if (!rows[r][col].isZero) return r;
  }
  return null;
}

/// [solveLinearSystem] for equations written with plain `int`s.
///
/// `solveLinearInts([[2, 0, 3], [0, 4, 1]])` is `[3/2, 1/4]`.
///
/// Use it for linear equations with whole number coefficients read from
/// the input, such as the claw machines in 2024 day 13, which ask how many
/// times to press A and B.
List<Fraction>? solveLinearInts(List<List<int>> augmented) =>
    solveLinearSystem([
      for (final row in augmented) [for (final v in row) Fraction.fromInt(v)],
    ]);

/// Where the paths `p1 + t1 * v1` and `p2 + t2 * v2` cross in 2D, or
/// `null` when they are parallel (including when they lie on one line).
///
/// [p1] and [p2] are starting points as `(x, y)`; [v1] and [v2] are the
/// steps per unit of time. `t1` and `t2` say when each path reaches the
/// crossing, so `t1 >= Fraction.zero` means it is in the first path's
/// future. For the hailstones `19, 13 @ -2, 1` and `18, 19 @ -1, -1`:
///
/// ```dart
/// final hit = intersectPaths((19, 13), (-2, 1), (18, 19), (-1, -1))!;
/// hit.x; // 43/3
/// hit.y; // 46/3
/// ```
///
/// Use it for line intersection of two trajectories (Cramer's rule), such
/// as 2023 day 24 part 1, which counts hailstone paths crossing inside a
/// test area.
({Fraction x, Fraction y, Fraction t1, Fraction t2})? intersectPaths(
  (int, int) p1,
  (int, int) v1,
  (int, int) p2,
  (int, int) v2,
) {
  final v1x = BigInt.from(v1.$1);
  final v1y = BigInt.from(v1.$2);
  final v2x = BigInt.from(v2.$1);
  final v2y = BigInt.from(v2.$2);
  final det = v2x * v1y - v1x * v2y;
  if (det == BigInt.zero) return null;
  final dx = BigInt.from(p2.$1) - BigInt.from(p1.$1);
  final dy = BigInt.from(p2.$2) - BigInt.from(p1.$2);
  final t1 = Fraction(v2x * dy - dx * v2y, det);
  final t2 = Fraction(v1x * dy - v1y * dx, det);
  return (
    x: Fraction.fromInt(p1.$1) + t1 * Fraction(v1x),
    y: Fraction.fromInt(p1.$2) + t1 * Fraction(v1y),
    t1: t1,
    t2: t2,
  );
}
