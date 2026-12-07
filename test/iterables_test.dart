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

  group('pairwise', () {
    test('pairs each item with the next', () {
      expect(pairwise([1, 4, 9, 16]), [(1, 4), (4, 9), (9, 16)]);
      expect(pairwise('abc'.split('')), [('a', 'b'), ('b', 'c')]);
    });

    test('gives nothing for fewer than 2 items', () {
      expect(pairwise(<int>[]), isEmpty);
      expect(pairwise([7]), isEmpty);
    });

    test('works on an endless sequence when limited', () {
      expect(pairwise(cycle([1, 2])).take(3), [(1, 2), (2, 1), (1, 2)]);
    });

    test('counts depth increases (2021 day 1 example)', () {
      final depths = [199, 200, 208, 210, 200, 207, 240, 269, 260, 263];
      expect(pairwise(depths).where((p) => p.$2 > p.$1).length, 7);
    });
  });

  group('windows', () {
    test('slides along by one', () {
      expect(windows([1, 2, 3, 4], 3), [
        [1, 2, 3],
        [2, 3, 4],
      ]);
      expect(windows([1, 2, 3], 1), [
        [1],
        [2],
        [3],
      ]);
      expect(windows([1, 2, 3], 3), [
        [1, 2, 3],
      ]);
    });

    test('gives nothing when there are fewer items than size', () {
      expect(windows([1, 2], 3), isEmpty);
      expect(windows(<int>[], 1), isEmpty);
    });

    test('each window is a new list', () {
      final all = windows([1, 2, 3], 2).toList();
      all[0][1] = 99;
      expect(all[1], [2, 3]);
    });

    test('works on an endless sequence when limited', () {
      expect(windows(cycle('ab'.split('')), 3).take(2), [
        ['a', 'b', 'a'],
        ['b', 'a', 'b'],
      ]);
    });

    test('rejects a size below 1', () {
      expect(() => windows([1, 2], 0), throwsArgumentError);
    });

    test('sums three readings at a time (2021 day 1 part 2 example)', () {
      final depths = [199, 200, 208, 210, 200, 207, 240, 269, 260, 263];
      final sums = windows(depths, 3).map((w) => w.reduce((a, b) => a + b));
      expect(pairwise(sums).where((p) => p.$2 > p.$1).length, 5);
    });

    test('finds the first 4 different characters (2022 day 6 example)', () {
      final chars = 'mjqjpqmgbljsphdztnvjfqwrcgsmlb'.split('');
      final start = windows(
        chars,
        4,
      ).toList().indexWhere((w) => w.toSet().length == 4);
      expect(start + 4, 7);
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
