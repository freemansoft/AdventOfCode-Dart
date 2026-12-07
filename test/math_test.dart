import 'package:aoc/math.dart';
import 'package:test/test.dart';

void main() {
  group('gcd and lcm', () {
    test('work on positive numbers', () {
      expect(gcd(12, 18), 6);
      expect(gcd(7, 13), 1);
      expect(lcm(4, 6), 12);
      expect(lcm(7, 13), 91);
    });

    test('handle zero', () {
      expect(gcd(0, 5), 5);
      expect(gcd(5, 0), 5);
      expect(gcd(0, 0), 0);
      expect(lcm(0, 5), 0);
      expect(lcm(5, 0), 0);
    });

    test('are never negative', () {
      expect(gcd(-12, 18), 6);
      expect(gcd(12, -18), 6);
      expect(lcm(-4, 6), 12);
      expect(lcm(-4, -6), 12);
    });
  });

  group('gcdAll and lcmAll', () {
    test('combine a list', () {
      expect(gcdAll([12, 18, 30]), 6);
      expect(lcmAll([3, 4, 6]), 12);
      expect(lcmAll([2, 3, 5, 7]), 210);
      expect(lcmAll([5]), 5);
    });

    test('find when loops with a shared factor line up', () {
      expect(lcmAll([101 * 10007, 103 * 10007, 107]), 101 * 103 * 107 * 10007);
    });

    test('throw on empty input', () {
      expect(() => gcdAll([]), throwsStateError);
      expect(() => lcmAll([]), throwsStateError);
    });
  });

  group('chineseRemainder', () {
    test('combines coprime moduli', () {
      expect(chineseRemainder([(2, 3), (3, 5)]), (remainder: 8, modulus: 15));
      expect(chineseRemainder([(2, 3), (3, 5), (2, 7)]), (
        remainder: 23,
        modulus: 105,
      ));
    });

    test('combines moduli that share a factor', () {
      expect(chineseRemainder([(1, 4), (3, 6)]), (remainder: 9, modulus: 12));
      expect(chineseRemainder([(2, 4), (2, 8)]), (remainder: 2, modulus: 8));
    });

    test('returns null when the congruences contradict', () {
      expect(chineseRemainder([(0, 4), (1, 6)]), isNull);
      expect(chineseRemainder([(1, 2), (2, 4)]), isNull);
    });

    test('normalises negative and large remainders', () {
      expect(chineseRemainder([(-1, 3), (8, 5)]), (remainder: 8, modulus: 15));
    });

    test('handles an empty list and modulus 1', () {
      expect(chineseRemainder([]), (remainder: 0, modulus: 1));
      expect(chineseRemainder([(5, 1), (2, 3)]), (remainder: 2, modulus: 3));
    });

    test('works when the moduli multiply past 2^40', () {
      const congruences = [(-7, 1000003), (123456, 1000033), (99, 1000037)];
      final result = chineseRemainder(congruences)!;
      expect(result.modulus, 1000003 * 1000033 * 1000037);
      expect(result.modulus, greaterThan(1 << 40));
      expect(result.remainder, inInclusiveRange(0, result.modulus - 1));
      for (final (r, m) in congruences) {
        expect(result.remainder % m, r % m);
      }
    });

    test('rejects a modulus that is not positive', () {
      expect(() => chineseRemainder([(1, 0)]), throwsArgumentError);
      expect(() => chineseRemainder([(1, -3)]), throwsArgumentError);
    });

    test('throws when the combined modulus is too big for an int', () {
      expect(
        () => chineseRemainder([(0, 1000000007), (0, 998244353), (0, 65537)]),
        throwsStateError,
      );
    });
  });

  group('nextValue and previousValue', () {
    test('extrapolate the AoC 2023 day 9 examples', () {
      expect(nextValue([0, 3, 6, 9, 12, 15]), 18);
      expect(previousValue([0, 3, 6, 9, 12, 15]), -3);
      expect(nextValue([1, 3, 6, 10, 15, 21]), 28);
      expect(previousValue([1, 3, 6, 10, 15, 21]), 0);
      expect(nextValue([10, 13, 16, 21, 30, 45]), 68);
      expect(previousValue([10, 13, 16, 21, 30, 45]), 5);
    });

    test('handle constant and single value sequences', () {
      expect(nextValue([4, 4, 4]), 4);
      expect(nextValue([0, 0]), 0);
      expect(nextValue([7]), 7);
      expect(previousValue([7]), 7);
    });

    test('throw on empty input', () {
      expect(() => nextValue([]), throwsArgumentError);
      expect(() => previousValue([]), throwsArgumentError);
    });
  });

  group('interpolateAt', () {
    int quadratic(int x) => 3 * x * x - 2 * x + 7;

    test('evaluates a quadratic through three points', () {
      final points = [
        for (final x in [0, 1, 2]) (x, quadratic(x)),
      ];
      expect(interpolateAt(points, 10), quadratic(10));
      expect(interpolateAt(points, -5), quadratic(-5));
      expect(interpolateAt(points, 1), quadratic(1));
    });

    test('jumps far ahead from evenly spaced samples', () {
      // Samples at 65, 196 and 327, as in AoC 2023 day 21 part 2.
      final points = [
        for (final x in [65, 196, 327]) (x, quadratic(x)),
      ];
      const far = 26501365;
      expect(interpolateAt(points, far), quadratic(far));
    });

    test('evaluates with the step number as x', () {
      int byStep(int n) => 5 * n * n + 11 * n + 2;
      final points = [
        for (final n in [0, 1, 2]) (n, byStep(n)),
      ];
      expect(interpolateAt(points, 202300), byStep(202300));
    });

    test('fits a line through two points and a constant through one', () {
      expect(interpolateAt([(1, 3), (3, 7)], 10), 21);
      expect(interpolateAt([(4, 9)], 100), 9);
    });

    test('rejects duplicate x and empty input', () {
      expect(() => interpolateAt([(1, 2), (1, 3)], 5), throwsArgumentError);
      expect(() => interpolateAt([], 5), throwsArgumentError);
    });

    test('throws when the value is not a whole number', () {
      // The line through (0, 0) and (2, 1) is y = x / 2.
      expect(() => interpolateAt([(0, 0), (2, 1)], 1), throwsStateError);
    });
  });
}
