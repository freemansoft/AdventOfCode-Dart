// Combinations, permutations, pairs and cartesian products.
//
// Each result is produced lazily as a new list, so it is safe to keep or
// change one without affecting the others.

/// Every way to choose [k] of [items], ignoring order, like Python's
/// `itertools.combinations`.
///
/// Results come in index order: `combinations([1, 2, 3], 2)` is
/// `[1, 2], [1, 3], [2, 3]`. There are `n! / (k! (n - k)!)` of them.
///
/// A [k] of 0 gives one empty list and a [k] larger than the list gives
/// nothing. Throws an [ArgumentError] when [k] is negative.
Iterable<List<T>> combinations<T>(List<T> items, int k) {
  if (k < 0) throw ArgumentError.value(k, 'k', 'must not be negative');
  return _combinations(List<T>.of(items, growable: false), k);
}

Iterable<List<T>> _combinations<T>(List<T> items, int k) sync* {
  final n = items.length;
  if (k > n) return;
  final indices = [for (var i = 0; i < k; i++) i];
  while (true) {
    yield [for (final i in indices) items[i]];
    // Find the rightmost index that can still move right.
    var i = k - 1;
    while (i >= 0 && indices[i] == n - k + i) {
      i--;
    }
    if (i < 0) return;
    indices[i]++;
    for (var j = i + 1; j < k; j++) {
      indices[j] = indices[j - 1] + 1;
    }
  }
}

/// Every ordering of [k] of [items], like Python's
/// `itertools.permutations`. Leave out [k] to order all of them.
///
/// Results come in index order: `permutations([1, 2, 3], 2)` is
/// `[1, 2], [1, 3], [2, 1], [2, 3], [3, 1], [3, 2]`. There are
/// `n! / (n - k)!` of them, which grows very fast.
///
/// A [k] of 0 gives one empty list and a [k] larger than the list gives
/// nothing. Throws an [ArgumentError] when [k] is negative.
Iterable<List<T>> permutations<T>(List<T> items, [int? k]) {
  final size = k ?? items.length;
  if (size < 0) throw ArgumentError.value(k, 'k', 'must not be negative');
  final copy = List<T>.of(items, growable: false);
  if (size > copy.length) return const [];
  return _permutations(copy, size, List.filled(copy.length, false), []);
}

Iterable<List<T>> _permutations<T>(
  List<T> items,
  int k,
  List<bool> used,
  List<T> chosen,
) sync* {
  if (chosen.length == k) {
    yield List.of(chosen);
    return;
  }
  for (var i = 0; i < items.length; i++) {
    if (used[i]) continue;
    used[i] = true;
    chosen.add(items[i]);
    yield* _permutations(items, k, used, chosen);
    chosen.removeLast();
    used[i] = false;
  }
}

/// Every unordered pair of different positions in [items], each once.
///
/// `pairs(['a', 'b', 'c'])` is `('a', 'b'), ('a', 'c'), ('b', 'c')`. Useful
/// for comparing every two things, such as antennas (2024 day 8) or
/// galaxies (2023 day 11). A list of n items gives `n * (n - 1) / 2` pairs.
Iterable<(T, T)> pairs<T>(List<T> items) sync* {
  final copy = List<T>.of(items, growable: false);
  for (var i = 0; i < copy.length; i++) {
    for (var j = i + 1; j < copy.length; j++) {
      yield (copy[i], copy[j]);
    }
  }
}

/// Every way to pick one item from each list in [choices], like Python's
/// `itertools.product`.
///
/// The last list changes fastest: `product([[1, 2], ['a', 'b']])` is
/// `[1, 'a'], [1, 'b'], [2, 'a'], [2, 'b']`. To try every operator between
/// `n + 1` numbers (2024 day 7):
///
/// ```dart
/// for (final ops in product(List.filled(n, ['+', '*']))) { ... }
/// ```
///
/// No lists gives one empty list; any empty list gives nothing.
Iterable<List<T>> product<T>(List<List<T>> choices) sync* {
  final lists = [for (final c in choices) List<T>.of(c, growable: false)];
  if (lists.any((list) => list.isEmpty)) return;
  final indices = List.filled(lists.length, 0);
  while (true) {
    yield [for (var i = 0; i < lists.length; i++) lists[i][indices[i]]];
    // Count up like an odometer, rightmost list first.
    var i = lists.length - 1;
    while (i >= 0 && indices[i] == lists[i].length - 1) {
      indices[i] = 0;
      i--;
    }
    if (i < 0) return;
    indices[i]++;
  }
}
