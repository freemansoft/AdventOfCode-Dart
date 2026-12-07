// A fixed list whose end joins back to its start.
//
// Search terms: ring, circle, circular list, circular buffer, wrap around,
// wraparound, modulo, mod, index wraps, negative index, forward distance,
// backward distance, steps around, clockwise, counter-clockwise, next
// occurrence, next match, rotate, rotation, deque rotate, halfway around.

import 'dart:math' as math;

/// A fixed list whose end joins back to its start, so positions wrap
/// around: on a ring of 6, position 7 is position 1 and position -1 is
/// position 5.
///
/// Use it for circular lists (circle, wrap around, modulo indexes), such as
/// comparing each digit with the next, or with the one halfway around, in
/// 2017 day 1; or counting the steps forward to the next match on a dial or
/// a repeating pattern.
///
/// ```dart
/// final ring = Ring('abcdef'.split(''));
/// ring[7];                      // 'b'
/// ring.forward(4, 1);           // 3: from 'e' forward to 'b'
/// ring.stepsTo('a', from: 4);   // 2: 'e' -> 'f' -> 'a'
/// ```
///
/// The items can't change. For a circle that grows or shrinks as you go,
/// such as the marble game of 2018 day 9 or the cups of 2020 day 23, use a
/// linked list or a `Map` from each item to the next instead.
class Ring<T> {
  /// A ring of [items], in order. Throws an [ArgumentError] when [items] is
  /// empty, since a ring needs at least one position.
  Ring(Iterable<T> items) : items = List.unmodifiable(items) {
    if (this.items.isEmpty) {
      throw ArgumentError.value(items, 'items', 'must not be empty');
    }
  }

  /// The items in order, starting at position 0. Can't be changed.
  final List<T> items;

  /// How many positions the ring has.
  int get length => items.length;

  /// [position] wrapped onto the ring, from 0 up to [length] - 1. Negative
  /// positions count back from the end, so -1 is the last.
  int wrap(int position) => position % length;

  /// The item at [position], after wrapping it onto the ring.
  T operator [](int position) => items[wrap(position)];

  /// The first position holding [item], or -1 if it isn't on the ring.
  int indexOf(T item) => items.indexOf(item);

  /// Steps forward (increasing positions, wrapping at the end) from [from]
  /// to [to]: from 0 up to [length] - 1, and 0 when they're the same.
  int forward(int from, int to) => (to - from) % length;

  /// Steps backward (decreasing positions, wrapping at the start) from
  /// [from] to [to]: from 0 up to [length] - 1, and 0 when they're the same.
  ///
  /// For two different positions, `forward(a, b) + backward(a, b)` is
  /// [length].
  int backward(int from, int to) => (from - to) % length;

  /// The fewer of the steps [forward] and [backward] from [from] to [to].
  int shortest(int from, int to) =>
      math.min(forward(from, to), backward(from, to));

  /// Steps forward from position [from] to the next position holding
  /// [item], or `null` if [item] isn't on the ring.
  ///
  /// The search starts at the position after [from], so when the only
  /// match is at [from] itself the answer is [length], a full lap. With
  /// [includeStart] true, a match at [from] counts and gives 0.
  ///
  /// Use it for "keep turning until you reach the next X" puzzles. Ties to
  /// the same item further on don't matter: it always finds the nearest.
  int? stepsTo(T item, {required int from, bool includeStart = false}) {
    final start = wrap(from);
    for (var steps = includeStart ? 0 : 1; steps <= length; steps++) {
      if (items[(start + steps) % length] == item) return steps;
    }
    return null;
  }

  /// The items once round the ring, starting at [start]:
  /// `Ring([1, 2, 3, 4]).rotated(1)` is `[2, 3, 4, 1]`. Like Python's
  /// `deque.rotate` with the opposite sign.
  List<T> rotated(int start) => [
    for (var i = 0; i < length; i++) this[start + i],
  ];

  @override
  String toString() => 'Ring($items)';
}
