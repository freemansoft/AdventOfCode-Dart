// Number ranges, endless sequences and min/max in one pass.

/// The whole numbers from 0 up to, but not including, [startOrStop]; or,
/// with [stop], from [startOrStop] up to [stop], counting by [step].
///
/// Works like Python's `range`:
///
/// * `range(4)` is `0, 1, 2, 3`
/// * `range(2, 5)` is `2, 3, 4`
/// * `range(10, 0, -3)` is `10, 7, 4, 1`
///
/// A negative [step] counts down. Throws an [ArgumentError] when [step] is 0.
Iterable<int> range(int startOrStop, [int? stop, int step = 1]) sync* {
  if (step == 0) throw ArgumentError.value(step, 'step', 'must not be 0');
  final start = stop == null ? 0 : startOrStop;
  final end = stop ?? startOrStop;
  if (step > 0) {
    for (var i = start; i < end; i += step) {
      yield i;
    }
  } else {
    for (var i = start; i > end; i += step) {
      yield i;
    }
  }
}

/// [items] repeated forever, such as a list of turns that starts over when
/// it runs out.
///
/// Stop with `take`, `elementAt` or `takeWhile`. An empty [items] gives an
/// empty sequence rather than looping forever.
Iterable<T> cycle<T>(Iterable<T> items) sync* {
  final list = List<T>.of(items, growable: false);
  if (list.isEmpty) return;
  while (true) {
    yield* list;
  }
}

/// [seed], then `next(seed)`, then `next(next(seed))`, and so on forever.
///
/// Runs a step by step simulation lazily:
///
/// * `iterate(state, step).elementAt(100)` is the state after 100 steps
/// * `iterate(1, (n) => n * 2).takeWhile((n) => n < 100)` is the powers of 2
///   below 100
/// * `iterate(0, (n) => n + 1)` counts up forever
Iterable<T> iterate<T>(T seed, T Function(T value) next) sync* {
  var value = seed;
  while (true) {
    yield value;
    value = next(value);
  }
}

/// The smallest and largest of [items], found in one pass.
///
/// Useful for a bounding box: `extent(points.map((p) => p.row))`. Throws a
/// [StateError] when [items] is empty. When several items tie, the first is
/// returned.
({T min, T max}) extent<T extends Comparable<Object?>>(Iterable<T> items) {
  final iterator = items.iterator;
  if (!iterator.moveNext()) throw StateError('No element');
  var min = iterator.current;
  var max = min;
  while (iterator.moveNext()) {
    final item = iterator.current;
    if (item.compareTo(min) < 0) min = item;
    if (item.compareTo(max) > 0) max = item;
  }
  return (min: min, max: max);
}
