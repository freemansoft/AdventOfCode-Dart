// Counting how often each item appears.
// Search terms: Counter, Python Counter, count, frequency, histogram, tally,
// occurrences, multiset, bag, most common, least common, mode.

import 'dart:collection';

/// How many times each item appears, like Python's `Counter`.
///
/// A [Counter] is a `Map` from item to count, so `keys`, `entries`,
/// `remove` and `length` all work. Looking up an item that was never added
/// gives 0 instead of `null`:
///
/// ```dart
/// final cards = Counter('KTJJT'.split(''));
/// cards['J']; // 2
/// cards['A']; // 0
/// cards.mostCommon(1); // [('T', 2)]
/// ```
///
/// Use it for:
///
/// * A frequency count or histogram that ranks something by how often its
///   parts repeat, such as 2023 day 7 (typing camel card hands).
/// * Tallying occurrences of a value in another list, such as 2024 day 1
///   (similarity score of two lists).
/// * Tracking how many of each kind there are instead of each one, such as
///   2021 day 6 (lanternfish by timer).
class Counter<T> extends MapBase<T, int> {
  /// Counts each of [items], or starts empty when [items] is left out.
  Counter([Iterable<T>? items]) {
    if (items != null) addItems(items);
  }

  final Map<T, int> _counts = {};

  /// The count for [key], or 0 when it was never added.
  @override
  int operator [](Object? key) => _counts[key] ?? 0;

  @override
  void operator []=(T key, int value) => _counts[key] = value;

  /// Adds [count] to the count for [item].
  void add(T item, [int count = 1]) =>
      _counts[item] = (_counts[item] ?? 0) + count;

  /// Adds 1 to the count for each of [items].
  ///
  /// The `addAll` method from `Map` instead adds the counts from another
  /// map, replacing any count already there.
  void addItems(Iterable<T> items) {
    for (final item in items) {
      add(item);
    }
  }

  /// The sum of all the counts.
  int get total => _counts.values.fold(0, (sum, count) => sum + count);

  /// Each item with its count, highest count first.
  ///
  /// Items with the same count stay in the order they were first added.
  /// With [n], only the first [n] items are returned.
  ///
  /// Use it for picking the most or least frequent item (the mode), such as
  /// 2016 day 6 (the most common letter in each column).
  List<(T, int)> mostCommon([int? n]) {
    final indexed =
        [
          for (final (index, entry) in _counts.entries.indexed)
            (index, entry.key, entry.value),
        ]..sort((a, b) {
          final byCount = b.$3.compareTo(a.$3);
          return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
        });
    final sorted = [for (final (_, item, count) in indexed) (item, count)];
    return n == null || n >= sorted.length ? sorted : sorted.sublist(0, n);
  }

  /// Each item with its count, lowest count first.
  ///
  /// Items with the same count stay in the order they were first added.
  /// With [n], only the first [n] items are returned.
  ///
  /// Use it for picking the most or least frequent item (the mode), such as
  /// 2016 day 6 (the most common letter in each column).
  List<(T, int)> leastCommon([int? n]) {
    final indexed =
        [
          for (final (index, entry) in _counts.entries.indexed)
            (index, entry.key, entry.value),
        ]..sort((a, b) {
          final byCount = a.$3.compareTo(b.$3);
          return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
        });
    final sorted = [for (final (_, item, count) in indexed) (item, count)];
    return n == null || n >= sorted.length ? sorted : sorted.sublist(0, n);
  }

  @override
  Iterable<T> get keys => _counts.keys;

  @override
  int get length => _counts.length;

  @override
  bool containsKey(Object? key) => _counts.containsKey(key);

  @override
  int? remove(Object? key) => _counts.remove(key);

  @override
  void clear() => _counts.clear();
}
