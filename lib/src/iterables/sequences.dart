// Number ranges, endless sequences, neighbouring pairs, sliding windows and
// min/max in one pass.
//
// Search terms: range, for loop, count up, count down, Python range,
// itertools.cycle, itertools.count, repeat forever, wrap around, iterate,
// simulation, steps, generations, generator, min, max, minmax, bounding box,
// pairwise, itertools.pairwise, consecutive, adjacent, neighbours, previous
// and next, sliding window, windows, windowed, rolling sum, moving average,
// differences, increasing, decreasing, marker, n consecutive.

/// The whole numbers from 0 up to, but not including, [startOrStop]; or,
/// with [stop], from [startOrStop] up to [stop], counting by [step].
///
/// Use it for looping over rows, columns or step counts, counting up, down
/// or by a step size.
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
/// Use it for instructions that repeat when they run out (itertools.cycle,
/// wrap around), such as the left/right turns of 2023 day 8, or frequency
/// changes repeated until one total is seen twice in 2018 day 1.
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

/// Each item of [items] paired with the one after it: `pairwise([1, 4, 9])`
/// is `(1, 4), (4, 9)`.
///
/// Use it for comparing neighbours (itertools.pairwise, consecutive or
/// adjacent items), such as counting depth readings that go up from the
/// last in 2021 day 1, checking that levels only rise or only fall by 1 to 3
/// in 2024 day 2, or the differences between values in 2023 day 9.
///
/// For example `for (final (a, b) in pairwise(list))`. The pairs overlap, so
/// there is one fewer pair than items, and fewer than 2 items gives none.
/// It runs lazily, so it works on endless sequences such as `cycle` when
/// limited with `take`.
///
/// For every pair, not just neighbours, use `pairs`; for runs longer than 2,
/// use `windows`; for chunks that don't overlap, use `slices(2)` from
/// `package:collection`.
Iterable<(T, T)> pairwise<T>(Iterable<T> items) sync* {
  final iterator = items.iterator;
  if (!iterator.moveNext()) return;
  var previous = iterator.current;
  while (iterator.moveNext()) {
    final current = iterator.current;
    yield (previous, current);
    previous = current;
  }
}

/// Every run of [size] neighbouring items in [items], sliding along by one:
/// `windows([1, 2, 3, 4], 3)` is `[1, 2, 3], [2, 3, 4]`.
///
/// Use it for sliding windows (rolling sums, n consecutive items), such as
/// summing three depth readings at a time in 2021 day 1 part 2, or finding
/// the first 4 characters that are all different in 2022 day 6.
///
/// Each window is a new list, so it is safe to keep or change. The windows
/// overlap, so there are `length - size + 1` of them, and none when [items]
/// is shorter than [size]. It runs lazily, so it works on endless sequences
/// such as `cycle` when limited with `take`. For pairs as records use
/// `pairwise`; for chunks that don't overlap use `slices` from
/// `package:collection`. Throws an [ArgumentError] when [size] is below 1.
Iterable<List<T>> windows<T>(Iterable<T> items, int size) {
  if (size < 1) throw ArgumentError.value(size, 'size', 'must be at least 1');
  return _windows(items, size);
}

Iterable<List<T>> _windows<T>(Iterable<T> items, int size) sync* {
  final window = <T>[];
  for (final item in items) {
    window.add(item);
    if (window.length > size) window.removeAt(0);
    if (window.length == size) yield List<T>.of(window);
  }
}

/// [seed], then `next(seed)`, then `next(next(seed))`, and so on forever.
///
/// Use it for step by step simulations where each state follows from the
/// last (generations, rounds, ticks), such as counting lanternfish after
/// 80 days in 2021 day 6.
///
/// It runs lazily:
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
/// Use it for bounding boxes (min and max at once, minmax), such as the
/// smallest rectangle around the elves in 2022 day 23, or spotting when the
/// moving points of 2018 day 10 draw their message.
///
/// For example `extent(points.map((p) => p.row))`. Throws a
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
