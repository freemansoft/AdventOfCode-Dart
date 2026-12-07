// Predicting the next value of a sequence, and fitting a polynomial through
// sample points.
//
// Search terms: extrapolate, predict next value, previous value, next term,
// sequence, differences, finite differences, polynomial, interpolation,
// Lagrange, quadratic fit, curve fit, numpy.polyfit, huge step count.

/// The value that comes after the end of [values], found by repeatedly
/// taking differences until they are all zero.
///
/// Use it for predicting (extrapolating) the next number of a sequence from
/// its differences, such as each sensor history's next reading in 2023
/// day 9.
///
/// `nextValue([1, 3, 6, 10, 15, 21])` is `28`. A sequence made by a
/// polynomial of degree less than the number of values is continued
/// exactly. Throws an [ArgumentError] when [values] is empty.
int nextValue(List<int> values) {
  if (values.isEmpty) throw ArgumentError.value(values, 'values', 'is empty');
  var row = values;
  var next = 0;
  while (row.isNotEmpty && row.any((value) => value != 0)) {
    next += row.last;
    row = [for (var i = 1; i < row.length; i++) row[i] - row[i - 1]];
  }
  return next;
}

/// The value that comes before the start of [values], found the same way as
/// [nextValue] but extending backwards.
///
/// Use it for extrapolating a sequence backwards to the value before the
/// first, such as part 2 of 2023 day 9.
///
/// `previousValue([10, 13, 16, 21, 30, 45])` is `5`. Throws an
/// [ArgumentError] when [values] is empty.
int previousValue(List<int> values) => nextValue(values.reversed.toList());

/// The value at [x] of the one polynomial that passes through every one of
/// [points], each an `(x, y)` pair.
///
/// Use it when an answer grows like a polynomial (quadratic fit,
/// interpolation): measure a few small steps, then jump to a huge one, such
/// as garden plots reachable in 26501365 steps (2023 day 21).
///
/// Three points fit a quadratic, four a cubic and so on.
///
/// ```dart
/// // y = x * x + 1
/// interpolateAt([(0, 1), (1, 2), (2, 5)], 10); // 101
/// ```
///
/// The arithmetic is exact, with no rounding. Throws an [ArgumentError] when
/// [points] is empty or two points share an x, and a [StateError] when the
/// answer is not a whole number or is too big for an `int`.
int interpolateAt(List<(int x, int y)> points, int x) {
  if (points.isEmpty) throw ArgumentError.value(points, 'points', 'is empty');
  final xs = [for (final (px, _) in points) BigInt.from(px)];
  if (xs.toSet().length != xs.length) {
    throw ArgumentError.value(points, 'points', 'has two points with one x');
  }
  final target = BigInt.from(x);
  // Lagrange form: add up y_i * prod(x - x_j) / prod(x_i - x_j) as one
  // fraction numerator / denominator.
  var numerator = BigInt.zero;
  var denominator = BigInt.one;
  for (var i = 0; i < points.length; i++) {
    var termNumerator = BigInt.from(points[i].$2);
    var termDenominator = BigInt.one;
    for (var j = 0; j < points.length; j++) {
      if (j == i) continue;
      termNumerator *= target - xs[j];
      termDenominator *= xs[i] - xs[j];
    }
    numerator = numerator * termDenominator + termNumerator * denominator;
    denominator *= termDenominator;
    final divisor = numerator.gcd(denominator);
    if (divisor > BigInt.one) {
      numerator ~/= divisor;
      denominator ~/= divisor;
    }
  }
  if (numerator % denominator != BigInt.zero) {
    throw StateError(
      'Value at $x is $numerator / $denominator, not a whole number',
    );
  }
  final value = numerator ~/ denominator;
  if (!value.isValidInt) {
    throw StateError('Value at $x is $value, too big for an int');
  }
  return value.toInt();
}
