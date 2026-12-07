import 'package:aoc/collections.dart';
import 'package:test/test.dart';

int _factorial(int n) => n <= 1 ? 1 : n * _factorial(n - 1);

int _choose(int n, int k) =>
    _factorial(n) ~/ (_factorial(k) * _factorial(n - k));

int _arrange(int n, int k) => _factorial(n) ~/ _factorial(n - k);

void main() {
  group('memoize', () {
    test('runs the function once per argument', () {
      var calls = 0;
      final square = memoize((int n) {
        calls++;
        return n * n;
      });
      expect(square(4), 16);
      expect(square(4), 16);
      expect(square(5), 25);
      expect(calls, 2);
    });

    test('makes a recursive Fibonacci fast', () {
      late final int Function(int) fib;
      fib = memoize((int n) => n < 2 ? n : fib(n - 1) + fib(n - 2));
      expect(fib(70), 190392490709135);
    });

    test('works with a record key, as in the doc example', () {
      late final int Function((String, int)) count;
      count = memoize(((String, int) key) {
        final (pattern, start) = key;
        if (start >= pattern.length) return start == pattern.length ? 1 : 0;
        return count((pattern, start + 1)) + count((pattern, start + 2));
      });
      // Ways to climb 70 steps one or two at a time: Fibonacci(71).
      expect(count(('x' * 70, 0)), 308061521170129);
    });

    test('caches null results', () {
      var calls = 0;
      final lookup = memoize((String s) {
        calls++;
        return s.isEmpty ? null : s.length;
      });
      expect(lookup(''), isNull);
      expect(lookup(''), isNull);
      expect(calls, 1);
    });
  });

  group('Counter', () {
    test('counts items and gives 0 for missing keys', () {
      final counter = Counter('KTJJT'.split(''));
      expect(counter['J'], 2);
      expect(counter['K'], 1);
      expect(counter['A'], 0);
      expect(counter.containsKey('A'), isFalse);
      expect(counter.length, 3);
    });

    test('add, addItems and total', () {
      final counter = Counter<int>()
        ..add(3)
        ..add(3, 4)
        ..addItems([1, 1, 2]);
      expect(counter[3], 5);
      expect(counter[1], 2);
      expect(counter.total, 8);
    });

    test('works as a Map', () {
      final counter = Counter(['a', 'b', 'a']);
      expect(counter.keys, ['a', 'b']);
      expect(counter.entries.map((e) => (e.key, e.value)), [
        ('a', 2),
        ('b', 1),
      ]);
      expect(counter.remove('a'), 2);
      expect(counter['a'], 0);
      counter['z'] = 9;
      expect(counter, {'b': 1, 'z': 9});
    });

    // Each test checks mostCommon and leastCommon on the same counter.
    test('most/leastCommon order by count, ties in first-seen order', () {
      // a:1 b:2 c:3 d:1, and 'a' is seen before 'd'.
      final counter = Counter('abcbcdc'.split(''));
      expect(counter.mostCommon(), [('c', 3), ('b', 2), ('a', 1), ('d', 1)]);
      expect(counter.leastCommon(), [('a', 1), ('d', 1), ('b', 2), ('c', 3)]);
    });

    test('most/leastCommon with a count return that many', () {
      final counter = Counter('abcbcdc'.split(''));
      expect(counter.mostCommon(2), [('c', 3), ('b', 2)]);
      expect(counter.leastCommon(2), [('a', 1), ('d', 1)]);
      // A count that splits the a/d tie keeps the one seen first.
      expect(counter.mostCommon(3), [('c', 3), ('b', 2), ('a', 1)]);
      expect(counter.leastCommon(1), [('a', 1)]);
      // 0 gives nothing; more than there are gives everything.
      expect(counter.mostCommon(0), isEmpty);
      expect(counter.leastCommon(0), isEmpty);
      expect(counter.mostCommon(10), hasLength(4));
      expect(counter.leastCommon(10), hasLength(4));
    });

    test('most/leastCommon use counts set directly, including 0', () {
      final counter = Counter<String>()
        ..add('x', 40)
        ..add('y', 7)
        ..add('z', 12);
      counter['w'] = 0;
      expect(counter.mostCommon(), [('x', 40), ('z', 12), ('y', 7), ('w', 0)]);
      expect(counter.leastCommon(), [('w', 0), ('y', 7), ('z', 12), ('x', 40)]);
    });

    test('most/leastCommon are empty for an empty counter', () {
      final counter = Counter<String>();
      expect(counter.mostCommon(), isEmpty);
      expect(counter.leastCommon(), isEmpty);
      expect(counter.mostCommon(3), isEmpty);
      expect(counter.leastCommon(3), isEmpty);
    });

    test('most/leastCommon follow add and remove', () {
      final counter = Counter('aab'.split(''))
        ..add('b', 5)
        ..add('c');
      expect(counter.mostCommon(), [('b', 6), ('a', 2), ('c', 1)]);
      expect(counter.leastCommon(), [('c', 1), ('a', 2), ('b', 6)]);
      counter.remove('c');
      expect(counter.mostCommon(), [('b', 6), ('a', 2)]);
      expect(counter.leastCommon(), [('a', 2), ('b', 6)]);
    });

    test('list similarity score (2024 day 1)', () {
      final left = [3, 4, 2, 1, 3, 3];
      final right = Counter([4, 3, 5, 3, 9, 3]);
      expect(left.fold(0, (sum, n) => sum + n * right[n]), 31);
    });
  });

  group('DefaultMap', () {
    test('creates a value on first lookup', () {
      final map = DefaultMap<String, List<int>>(() => []);
      map['a'].add(1);
      map['a'].add(2);
      expect(map['a'], [1, 2]);
      expect(map, hasLength(1));
    });

    test('containsKey does not create entries', () {
      final map = DefaultMap<String, int>(() => 0);
      expect(map.containsKey('x'), isFalse);
      expect(map, isEmpty);
      expect(map['x'], 0);
      expect(map.containsKey('x'), isTrue);
    });

    test('counts with [] and []=', () {
      final map = DefaultMap<String, int>(() => 0);
      for (final c in 'banana'.split('')) {
        map[c] += 1;
      }
      expect(map, {'b': 1, 'a': 3, 'n': 2});
      expect(map.remove('a'), 3);
      expect(map.keys, ['b', 'n']);
    });

    test('rejects a key of the wrong type', () {
      final map = DefaultMap<String, int>(() => 0);
      const Object key = 1;
      expect(() => map[key], throwsArgumentError);
      expect(map, isEmpty);
    });
  });

  group('combinations', () {
    test('come in index order', () {
      expect(combinations([1, 2, 3], 2), [
        [1, 2],
        [1, 3],
        [2, 3],
      ]);
    });

    test('count matches n choose k', () {
      final items = List.generate(7, (i) => i);
      for (var k = 0; k <= 7; k++) {
        expect(combinations(items, k).length, _choose(7, k), reason: 'k=$k');
      }
    });

    test('edge cases', () {
      expect(combinations([1, 2], 0), [<int>[]]);
      expect(combinations([1, 2], 3), isEmpty);
      expect(combinations(<int>[], 0), [<int>[]]);
      expect(() => combinations([1, 2], -1), throwsArgumentError);
    });

    test('each result is a new list', () {
      final results = combinations([1, 2, 3], 1).toList();
      results[0].add(9);
      expect(results[1], [2]);
    });
  });

  group('permutations', () {
    test('come in index order', () {
      expect(permutations([1, 2, 3], 2), [
        [1, 2],
        [1, 3],
        [2, 1],
        [2, 3],
        [3, 1],
        [3, 2],
      ]);
      expect(permutations(['a', 'b']), [
        ['a', 'b'],
        ['b', 'a'],
      ]);
    });

    test('count matches n! / (n - k)!', () {
      final items = List.generate(6, (i) => i);
      for (var k = 0; k <= 6; k++) {
        expect(permutations(items, k).length, _arrange(6, k), reason: 'k=$k');
      }
    });

    test('edge cases', () {
      expect(permutations([1, 2], 0), [<int>[]]);
      expect(permutations([1, 2], 3), isEmpty);
      expect(permutations(<int>[]), [<int>[]]);
      expect(() => permutations([1, 2], -1), throwsArgumentError);
    });
  });

  group('pairs', () {
    test('every unordered pair once', () {
      expect(pairs(['a', 'b', 'c']), [('a', 'b'), ('a', 'c'), ('b', 'c')]);
      expect(pairs(List.generate(10, (i) => i)).length, 45);
      expect(pairs([1]), isEmpty);
    });
  });

  group('product', () {
    test('last list changes fastest', () {
      expect(
        product([
          [1, 2],
          [3, 4],
        ]),
        [
          [1, 3],
          [1, 4],
          [2, 3],
          [2, 4],
        ],
      );
    });

    test('size is the product of the list lengths', () {
      expect(product(List.filled(5, ['+', '*'])).length, 32);
      expect(
        product([
          [1, 2, 3],
          [4, 5],
          [6, 7, 8, 9],
        ]).length,
        24,
      );
    });

    test('edge cases', () {
      expect(product(<List<int>>[]), [<int>[]]);
      expect(
        product([
          [1, 2],
          <int>[],
        ]),
        isEmpty,
      );
    });
  });
}
