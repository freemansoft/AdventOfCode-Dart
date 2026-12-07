// Ranges of whole numbers that can be split, shifted and merged without
// listing every number in them.
//
// Search terms: interval, intervals, range, ranges, span, spans, overlap,
// intersection, intersect, union, merge intervals, merge ranges, split range,
// subtract, difference, shift, offset, map ranges, seeds, almanac, coverage,
// covered count, gaps, too many numbers to list, billions of numbers.

import 'package:meta/meta.dart';

/// The whole numbers from [start] up to, but not including, [end].
///
/// Use it for:
///
/// * an interval, range or span with too many numbers to list, moved by
///   its two ends, such as 2023 day 5, billions of seeds through maps.
/// * interval overlap, containment and intersection checks, such as
///   2022 day 4, comparing the sections two elves must clean.
///
/// Three ways to make the same range:
///
/// * `IntRange(3, 7)` holds `3, 4, 5, 6`
/// * `IntRange.inclusive(3, 6)` is the same range
/// * `IntRange.ofLength(3, 4)` is the same range again
///
/// A range whose [start] equals its [end] is empty.
@immutable
class IntRange implements Comparable<IntRange> {
  /// The numbers from [start] up to, but not including, [end].
  ///
  /// `IntRange(3, 7)` holds `3, 4, 5, 6`. `IntRange(5, 5)` is empty. Throws
  /// an [ArgumentError] when [end] is less than [start].
  IntRange(this.start, this.end) {
    if (end < start) {
      throw ArgumentError.value(end, 'end', 'must not be less than $start');
    }
  }

  /// The numbers from [first] up to and including [last].
  ///
  /// `IntRange.inclusive(3, 6)` holds `3, 4, 5, 6`, the same as
  /// `IntRange(3, 7)`. Pass `last` one less than `first` for an empty range.
  IntRange.inclusive(int first, int last) : this(first, last + 1);

  /// The [length] numbers counting up from [start].
  ///
  /// `IntRange.ofLength(79, 14)` is the seeds `79` to `92`, as in a seed
  /// range pair. Throws an [ArgumentError] when [length] is negative.
  IntRange.ofLength(int start, int length) : this(start, start + length);

  /// The first number in the range, or where an empty range sits.
  final int start;

  /// One past the last number in the range.
  final int end;

  /// How many numbers the range holds: `IntRange(3, 7).length` is 4.
  int get length => end - start;

  /// Whether the range holds no numbers, such as `IntRange(5, 5)`.
  bool get isEmpty => end == start;

  /// The largest number in the range: `IntRange(3, 7).last` is 6.
  ///
  /// Throws a [StateError] when the range is empty.
  int get last {
    if (isEmpty) throw StateError('No element');
    return end - 1;
  }

  /// Whether [value] is in the range: `IntRange(3, 7).contains(7)` is false.
  bool contains(int value) => value >= start && value < end;

  /// Whether this range and [other] share at least one number.
  ///
  /// Ranges that only touch, such as `[3, 5)` and `[5, 8)`, do not overlap.
  /// An empty range overlaps nothing.
  bool overlaps(IntRange other) =>
      !isEmpty && !other.isEmpty && start < other.end && other.start < end;

  /// The numbers in both this range and [other], or null when they share
  /// none.
  ///
  /// `IntRange(3, 7).intersect(IntRange(5, 10))` is `[5, 7)`.
  IntRange? intersect(IntRange other) {
    if (!overlaps(other)) return null;
    return IntRange(
      start > other.start ? start : other.start,
      end < other.end ? end : other.end,
    );
  }

  /// The parts of this range not in [other], lowest first.
  ///
  /// Use it to subtract one interval from another (range difference) and
  /// keep the rest, such as 2023 day 5, where seeds outside a map line pass
  /// through unchanged.
  ///
  /// Gives 0, 1 or 2 non-empty pieces:
  ///
  /// * `IntRange(0, 10).subtract(IntRange(3, 5))` is `[0, 3)` and `[5, 10)`
  /// * `IntRange(0, 10).subtract(IntRange(5, 20))` is `[0, 5)`
  /// * `IntRange(3, 5).subtract(IntRange(0, 10))` is empty
  List<IntRange> subtract(IntRange other) {
    if (isEmpty) return [];
    if (!overlaps(other)) return [this];
    return [
      if (start < other.start) IntRange(start, other.start),
      if (other.end < end) IntRange(other.end, end),
    ];
  }

  /// This range moved by [offset]: `IntRange(3, 7).shift(10)` is `[13, 17)`.
  IntRange shift(int offset) => IntRange(start + offset, end + offset);

  /// This range cut in two at [value]: the numbers below [value], then the
  /// numbers at or above it.
  ///
  /// A part with no numbers is null, so cutting at or before [start] gives
  /// `(null, this)` and cutting at or past [end] gives `(this, null)`:
  ///
  /// * `IntRange(0, 10).splitAt(4)` is `([0, 4), [4, 10))`
  /// * `IntRange(0, 10).splitAt(0)` is `(null, [0, 10))`
  ///
  /// Use it to split a range or interval on a rule like `x < 1351` that
  /// sends part each way, such as 2023 day 19, counting every part rating a
  /// workflow accepts.
  (IntRange?, IntRange?) splitAt(int value) => (
    value > start && !isEmpty
        ? IntRange(start, value < end ? value : end)
        : null,
    value < end && !isEmpty
        ? IntRange(value > start ? value : start, end)
        : null,
  );

  /// Every number in the range, lowest first.
  ///
  /// Only for small ranges or brute force checks:
  /// `IntRange(3, 7).values` is `3, 4, 5, 6`.
  Iterable<int> get values => Iterable.generate(length, (i) => start + i);

  /// Orders ranges by [start], then by [end], so sorting a list puts the
  /// lowest range first.
  @override
  int compareTo(IntRange other) {
    final byStart = start.compareTo(other.start);
    return byStart != 0 ? byStart : end.compareTo(other.end);
  }

  /// Ranges are equal when they have the same [start] and [end].
  ///
  /// Two empty ranges at different places are not equal.
  @override
  bool operator ==(Object other) =>
      other is IntRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  /// The range written as `[start, end)`, such as `[3, 7)`.
  @override
  String toString() => '[$start, $end)';
}

/// [ranges] sorted, with overlapping and touching ranges joined into one.
///
/// Use it for:
///
/// * merging intervals into their union to count coverage, such as
///   2022 day 15, the squares in one row where no beacon can be.
/// * finding gaps between merged ranges, such as 2016 day 20, the lowest
///   IP address no firewall rule blocks.
///
/// Empty ranges are dropped. The pieces no longer overlap, so the total
/// covered = sum of lengths:
///
/// * `[1, 5)`, `[3, 8)` and `[8, 10)` give `[1, 10)`
/// * `[1, 3)` and `[5, 7)` stay apart
///
/// `mergeRanges(ranges).fold(0, (sum, r) => sum + r.length)` counts the
/// numbers covered by any of the ranges.
List<IntRange> mergeRanges(Iterable<IntRange> ranges) {
  final sorted = ranges.where((range) => !range.isEmpty).toList()..sort();
  final merged = <IntRange>[];
  for (final range in sorted) {
    if (merged.isNotEmpty && range.start <= merged.last.end) {
      final previous = merged.removeLast();
      merged.add(
        IntRange(
          previous.start,
          range.end > previous.end ? range.end : previous.end,
        ),
      );
    } else {
      merged.add(range);
    }
  }
  return merged;
}

/// A rule that moves the numbers in [source] by [offset].
///
/// Use it for one line of a map ranges puzzle (shift a range by an
/// offset), such as a 2023 day 5 almanac map, where
/// `RangeShift(source: IntRange(98, 100), offset: -48)` sends 98 to 50 and
/// 99 to 51.
@immutable
class RangeShift {
  /// A rule moving the numbers in [source] by [offset].
  const RangeShift({required this.source, required this.offset});

  /// A rule from a map line `destinationStart sourceStart length`.
  ///
  /// `RangeShift.fromAlmanac(50, 98, 2)` sends 98 to 50 and 99 to 51, as in
  /// a 2023 day 5 map such as `seed-to-soil`.
  factory RangeShift.fromAlmanac(
    int destinationStart,
    int sourceStart,
    int length,
  ) => RangeShift(
    source: IntRange.ofLength(sourceStart, length),
    offset: destinationStart - sourceStart,
  );

  /// The numbers this rule moves.
  final IntRange source;

  /// How far each number in [source] moves; negative moves it down.
  final int offset;

  /// Rules are equal when they have the same [source] and [offset].
  @override
  bool operator ==(Object other) =>
      other is RangeShift && other.source == source && other.offset == offset;

  @override
  int get hashCode => Object.hash(source, offset);

  /// The rule written like `[98, 100) -> -48`.
  @override
  String toString() => '$source -> $offset';
}

/// [ranges] after one round of [shifts], merged with [mergeRanges].
///
/// Use it to map ranges through a chain of maps when there are too many
/// numbers to list, such as 2023 day 5, following seed ranges through the
/// almanac to the lowest location.
///
/// Each part of an input range inside a shift's source moves by that
/// shift's offset; parts inside no source pass through unchanged. Each part
/// moves at most once, so this is one map step, such as seed to soil. Chain
/// calls for several maps:
///
/// ```dart
/// var current = seedRanges;
/// for (final map in maps) {
///   current = applyShifts(current, map);
/// }
/// final lowest = current.first.start;
/// ```
///
/// Assumes the shift sources do not overlap each other; when they do, the
/// first matching shift wins for the shared numbers.
List<IntRange> applyShifts(
  Iterable<IntRange> ranges,
  Iterable<RangeShift> shifts,
) {
  final shiftList = shifts.toList();
  final result = <IntRange>[];
  for (final range in ranges) {
    var unshifted = [range];
    for (final shift in shiftList) {
      final remaining = <IntRange>[];
      for (final piece in unshifted) {
        final covered = piece.intersect(shift.source);
        if (covered != null) result.add(covered.shift(shift.offset));
        remaining.addAll(piece.subtract(shift.source));
      }
      unshifted = remaining;
    }
    result.addAll(unshifted);
  }
  return mergeRanges(result);
}
