// Greatest common divisor, least common multiple and the Chinese remainder
// theorem.
//
// Search terms: gcd, greatest common divisor, lcm, least common multiple,
// Chinese remainder theorem, CRT, modular arithmetic, modulo, congruence,
// loops line up, period, math.gcd, math.lcm, sympy crt.
//
// Dart already covers the rest of modular arithmetic, so it is not wrapped
// here: `a.modPow(e, m)` raises to a power modulo `m`, `a.modInverse(m)`
// finds the inverse modulo `m`, and `a % m` is never negative when `m` is
// positive. `BigInt` has the same methods for numbers too big for an `int`.

/// The greatest common divisor of [a] and [b], never negative.
///
/// Use it for reducing a step or fraction to its smallest whole-number size,
/// such as finding which asteroids hide others along a line of sight
/// (2019 day 10).
///
/// `gcd(12, 18)` is `6`. `gcd(0, x)` is `x.abs()`, and `gcd(0, 0)` is `0`.
int gcd(int a, int b) => a.gcd(b);

/// The least common multiple of [a] and [b], never negative.
///
/// Use it for finding when two loops line up again (least common multiple,
/// LCM). For more than two loops use [lcmAll].
///
/// `lcm(4, 6)` is `12`. `lcm(0, x)` is `0`.
int lcm(int a, int b) {
  if (a == 0 || b == 0) return 0;
  return (a ~/ gcd(a, b) * b).abs();
}

/// The greatest common divisor of all of [values].
///
/// Use it for finding the largest step (greatest common divisor, GCD) that
/// divides every one of several numbers.
///
/// `gcdAll([12, 18, 30])` is `6`. Throws a [StateError] when [values] is
/// empty.
int gcdAll(Iterable<int> values) => values.reduce(gcd);

/// The least common multiple of all of [values]: the first step at which
/// loops of these lengths all line up again.
///
/// Use it for finding when several repeating loops line up again (least
/// common multiple, LCM, period), such as ghosts walking separate loops
/// until all stand on an end at once (2023 day 8) or moons repeating axis
/// by axis (2019 day 12).
///
/// `lcmAll([3, 4, 6])` is `12`. Throws a [StateError] when [values] is
/// empty.
int lcmAll(Iterable<int> values) => values.reduce(lcm);

/// The numbers `x` with `x % modulus == remainder` for every one of
/// [congruences], as one combined `(remainder, modulus)`.
///
/// Use it for finding the first time several repeating schedules all hit
/// their offsets (Chinese remainder theorem, CRT, modular congruences), such
/// as buses leaving at set offsets (2020 day 13) or spinning discs lining up
/// their slots (2016 day 15).
///
/// Every answer is `remainder + k * modulus` for some whole `k`, and
/// `remainder` is the smallest one that is not negative. For example, bus
/// timetables where `x % 3 == 2` and `x % 5 == 3`:
///
/// ```dart
/// chineseRemainder([(2, 3), (3, 5)]); // (remainder: 8, modulus: 15)
/// ```
///
/// The moduli do not need to be coprime: `[(1, 4), (3, 6)]` gives
/// `(remainder: 9, modulus: 12)`. Returns `null` when no number fits them
/// all, such as `[(0, 4), (1, 6)]`. Remainders may be negative or larger
/// than their modulus. An empty [congruences] gives `(remainder: 0,
/// modulus: 1)`, which every number fits.
///
/// Throws an [ArgumentError] when a modulus is not positive, and a
/// [StateError] when the combined modulus is too big for an `int`.
({int remainder, int modulus})? chineseRemainder(
  Iterable<(int remainder, int modulus)> congruences,
) {
  var remainder = BigInt.zero;
  var modulus = BigInt.one;
  for (final (r, m) in congruences) {
    if (m <= 0) throw ArgumentError.value(m, 'modulus', 'must be positive');
    final otherModulus = BigInt.from(m);
    final otherRemainder = BigInt.from(r) % otherModulus;
    final divisor = modulus.gcd(otherModulus);
    final gap = otherRemainder - remainder;
    if (gap % divisor != BigInt.zero) return null;
    // Find k with remainder + modulus * k == otherRemainder, modulo
    // otherModulus. Dividing through by the gcd makes modulus invertible.
    final step = otherModulus ~/ divisor;
    final k = step == BigInt.one
        ? BigInt.zero
        : (gap ~/ divisor) * (modulus ~/ divisor).modInverse(step) % step;
    remainder += modulus * k;
    modulus *= step;
    remainder %= modulus;
  }
  if (!modulus.isValidInt) {
    throw StateError('Combined modulus $modulus is too big for an int');
  }
  return (remainder: remainder.toInt(), modulus: modulus.toInt());
}
