import 'package:aoc/ranges.dart';
import 'package:test/test.dart';

IntRange r(int start, int end) => IntRange(start, end);

// The example from Advent of Code 2023 day 5.
const _seeds = [79, 14, 55, 13];
const _maps = [
  [
    [50, 98, 2],
    [52, 50, 48],
  ],
  [
    [0, 15, 37],
    [37, 52, 2],
    [39, 0, 15],
  ],
  [
    [49, 53, 8],
    [0, 11, 42],
    [42, 0, 7],
    [57, 7, 4],
  ],
  [
    [88, 18, 7],
    [18, 25, 70],
  ],
  [
    [45, 77, 23],
    [81, 45, 19],
    [68, 64, 13],
  ],
  [
    [0, 69, 1],
    [1, 0, 69],
  ],
  [
    [60, 56, 37],
    [56, 93, 4],
  ],
];

List<List<RangeShift>> get _shifts => [
  for (final map in _maps)
    [for (final line in map) RangeShift.fromAlmanac(line[0], line[1], line[2])],
];

int _mapOne(int value, List<RangeShift> shifts) {
  for (final shift in shifts) {
    if (shift.source.contains(value)) return value + shift.offset;
  }
  return value;
}

void main() {
  group('IntRange constructors', () {
    test('are half-open', () {
      expect(r(3, 7).values, [3, 4, 5, 6]);
      expect(r(3, 7).length, 4);
      expect(r(3, 7).last, 6);
      expect(r(3, 7).toString(), '[3, 7)');
    });

    test('inclusive and ofLength match the plain constructor', () {
      expect(IntRange.inclusive(3, 6), r(3, 7));
      expect(IntRange.ofLength(3, 4), r(3, 7));
      expect(IntRange.inclusive(3, 2).isEmpty, isTrue);
      expect(IntRange.ofLength(3, 0).isEmpty, isTrue);
    });

    test('allow an empty range', () {
      final empty = r(5, 5);
      expect(empty.isEmpty, isTrue);
      expect(empty.length, 0);
      expect(empty.values, isEmpty);
      expect(empty.contains(5), isFalse);
      expect(() => empty.last, throwsStateError);
    });

    test('reject an end before the start', () {
      expect(() => r(5, 4), throwsArgumentError);
      expect(() => IntRange.inclusive(5, 3), throwsArgumentError);
      expect(() => IntRange.ofLength(5, -1), throwsArgumentError);
    });
  });

  group('IntRange basics', () {
    test('contains checks both ends', () {
      expect(r(3, 7).contains(3), isTrue);
      expect(r(3, 7).contains(6), isTrue);
      expect(r(3, 7).contains(7), isFalse);
      expect(r(3, 7).contains(2), isFalse);
    });

    test('equality, hashCode and ordering', () {
      expect(r(1, 2), r(1, 2));
      expect(r(1, 2).hashCode, r(1, 2).hashCode);
      expect(r(1, 2), isNot(r(1, 3)));
      expect(r(5, 5), isNot(r(6, 6)));
      expect([r(3, 9), r(1, 5), r(1, 2)]..sort(), [r(1, 2), r(1, 5), r(3, 9)]);
    });

    test('shift moves both ends', () {
      expect(r(3, 7).shift(10), r(13, 17));
      expect(r(3, 7).shift(-5), r(-2, 2));
    });
  });

  group('intersect, overlaps and subtract', () {
    final base = r(10, 20);

    test('disjoint', () {
      expect(base.overlaps(r(30, 40)), isFalse);
      expect(base.intersect(r(30, 40)), isNull);
      expect(base.subtract(r(30, 40)), [base]);
      expect(base.subtract(r(0, 5)), [base]);
    });

    test('touching', () {
      expect(base.overlaps(r(20, 25)), isFalse);
      expect(base.intersect(r(20, 25)), isNull);
      expect(base.intersect(r(5, 10)), isNull);
      expect(base.subtract(r(20, 25)), [base]);
      expect(base.subtract(r(5, 10)), [base]);
    });

    test('other contains this', () {
      expect(base.intersect(r(0, 30)), base);
      expect(base.intersect(base), base);
      expect(base.subtract(r(0, 30)), isEmpty);
      expect(base.subtract(base), isEmpty);
    });

    test('other contained in this', () {
      expect(base.intersect(r(12, 15)), r(12, 15));
      expect(base.subtract(r(12, 15)), [r(10, 12), r(15, 20)]);
      expect(base.subtract(r(10, 15)), [r(15, 20)]);
      expect(base.subtract(r(15, 20)), [r(10, 15)]);
    });

    test('partial overlap on the left', () {
      expect(base.intersect(r(5, 15)), r(10, 15));
      expect(base.subtract(r(5, 15)), [r(15, 20)]);
    });

    test('partial overlap on the right', () {
      expect(base.intersect(r(15, 25)), r(15, 20));
      expect(base.subtract(r(15, 25)), [r(10, 15)]);
    });

    test('empty ranges overlap nothing', () {
      expect(base.overlaps(r(15, 15)), isFalse);
      expect(base.intersect(r(15, 15)), isNull);
      expect(base.subtract(r(15, 15)), [base]);
      expect(r(15, 15).subtract(base), isEmpty);
    });
  });

  group('splitAt', () {
    final base = r(10, 20);

    test('in the middle', () {
      expect(base.splitAt(14), (r(10, 14), r(14, 20)));
    });

    test('at or before the start', () {
      expect(base.splitAt(10), (null, base));
      expect(base.splitAt(-3), (null, base));
    });

    test('at the last value and at or past the end', () {
      expect(base.splitAt(19), (r(10, 19), r(19, 20)));
      expect(base.splitAt(20), (base, null));
      expect(base.splitAt(99), (base, null));
    });

    test('an empty range gives two nulls', () {
      expect(r(5, 5).splitAt(5), (null, null));
    });
  });

  group('mergeRanges', () {
    test('joins overlapping and touching ranges and sorts', () {
      expect(mergeRanges([r(8, 10), r(3, 8), r(1, 5)]), [r(1, 10)]);
      expect(mergeRanges([r(1, 10), r(2, 3)]), [r(1, 10)]);
    });

    test('keeps gaps', () {
      expect(mergeRanges([r(5, 7), r(1, 3)]), [r(1, 3), r(5, 7)]);
    });

    test('drops empty ranges', () {
      expect(mergeRanges([r(4, 4), r(1, 3), r(3, 3)]), [r(1, 3)]);
      expect(mergeRanges([r(4, 4)]), isEmpty);
      expect(mergeRanges(<IntRange>[]), isEmpty);
    });

    test('total covered is the sum of lengths', () {
      final merged = mergeRanges([r(0, 5), r(3, 9), r(20, 22), r(21, 21)]);
      final total = merged.fold(0, (sum, range) => sum + range.length);
      expect(total, 11);
    });
  });

  group('RangeShift', () {
    test('fromAlmanac reads destination, source, length', () {
      final shift = RangeShift.fromAlmanac(50, 98, 2);
      expect(shift.source, r(98, 100));
      expect(shift.offset, -48);
      expect(shift, RangeShift(source: r(98, 100), offset: -48));
    });
  });

  group('applyShifts', () {
    test('moves covered parts and passes the rest through', () {
      final shifts = [
        RangeShift(source: r(10, 20), offset: 100),
        RangeShift(source: r(30, 35), offset: -30),
      ];
      // 30..35 lands on 0..5 and joins the untouched 5..10.
      expect(applyShifts([r(5, 40)], shifts), [
        r(0, 10),
        r(20, 30),
        r(35, 40),
        r(110, 120),
      ]);
    });

    test('moves each part only once', () {
      final shifts = [
        RangeShift(source: r(0, 10), offset: 10),
        RangeShift(source: r(10, 20), offset: 10),
      ];
      expect(applyShifts([r(0, 10)], shifts), [r(10, 20)]);
    });

    test('with no shifts merges the input', () {
      expect(applyShifts([r(5, 8), r(1, 5)], []), [r(1, 8)]);
    });

    test('2023 day 5 example: part 1 is 35, part 2 is 46', () {
      List<IntRange> run(List<IntRange> start) {
        var current = start;
        for (final map in _shifts) {
          current = applyShifts(current, map);
        }
        return current;
      }

      final singles = [for (final seed in _seeds) IntRange.ofLength(seed, 1)];
      expect(run(singles).first.start, 35);

      final pairs = [
        for (var i = 0; i < _seeds.length; i += 2)
          IntRange.ofLength(_seeds[i], _seeds[i + 1]),
      ];
      expect(run(pairs).first.start, 46);
    });

    test('matches brute force over every value', () {
      final pairs = [IntRange.ofLength(79, 14), IntRange.ofLength(55, 13)];
      var expected = {for (final p in pairs) ...p.values};
      var current = pairs;
      for (final map in _shifts) {
        expected = {for (final v in expected) _mapOne(v, map)};
        current = applyShifts(current, map);
        expect({for (final range in current) ...range.values}, expected);
      }
    });
  });
}
