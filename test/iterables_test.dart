import 'package:aoc/iterables.dart';
import 'package:test/test.dart';

void main() {
  group('range', () {
    test('counts like Python range', () {
      expect(range(4), [0, 1, 2, 3]);
      expect(range(2, 5), [2, 3, 4]);
      expect(range(0, 10, 3), [0, 3, 6, 9]);
      expect(range(10, 0, -3), [10, 7, 4, 1]);
    });

    test('gives ints that can index a list', () {
      const letters = ['a', 'b', 'c'];
      expect([for (final i in range(3)) letters[i]], letters);
    });

    test('is empty when stop is not past start', () {
      expect(range(0), isEmpty);
      expect(range(5, 2), isEmpty);
      expect(range(2, 5, -1), isEmpty);
    });

    test('rejects a step of 0', () {
      expect(() => range(0, 5, 0).toList(), throwsArgumentError);
    });
  });

  group('cycle', () {
    test('repeats forever', () {
      expect(cycle('LR'.split('')).take(5), ['L', 'R', 'L', 'R', 'L']);
    });

    test('is empty for empty input', () {
      expect(cycle(<int>[]), isEmpty);
    });
  });

  group('iterate', () {
    test('applies next repeatedly, starting with the seed', () {
      expect(iterate(1, (n) => n * 2).take(5), [1, 2, 4, 8, 16]);
      expect(iterate('a', (s) => '${s}a').elementAt(2), 'aaa');
    });
  });

  group('extent', () {
    test('finds min and max in one pass', () {
      final (:min, :max) = extent([3, -1, 7, 2]);
      expect(min, -1);
      expect(max, 7);
    });

    test('works on any Comparable', () {
      expect(extent(['pear', 'apple', 'fig']), (min: 'apple', max: 'pear'));
    });

    test('throws on empty input', () {
      expect(() => extent(<int>[]), throwsStateError);
    });
  });
}
