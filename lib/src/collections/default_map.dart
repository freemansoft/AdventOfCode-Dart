// A map that fills in missing values.
// Search terms: defaultdict, default map, default value, group by, grouping,
// bucket, multimap, adjacency list, putIfAbsent.

import 'dart:collection';

/// A `Map` that creates a value the first time a key is looked up, like
/// Python's `defaultdict`.
///
/// Use it for grouping by a key (group by, buckets) or building an adjacency
/// list of neighbours, such as 2024 day 8 (antennas by frequency) and
/// 2024 day 23 (each computer's connections).
///
/// Each key can start with an empty list:
///
/// ```dart
/// final byLetter = DefaultMap<String, List<String>>(() => []);
/// for (final word in ['ant', 'bee', 'ape']) {
///   byLetter[word[0]].add(word);
/// }
/// byLetter['a']; // ['ant', 'ape']
/// ```
///
/// Only looking a key up with `[]` adds it. [containsKey] and the other
/// `Map` methods never add entries.
class DefaultMap<K, V> extends MapBase<K, V> {
  /// An empty map that calls [ifAbsent] to make the value for a new key.
  DefaultMap(this.ifAbsent);

  /// Makes the starting value for a key that is not in the map yet.
  final V Function() ifAbsent;

  final Map<K, V> _map = {};

  /// The value for [key]. When [key] is missing, a new value from
  /// [ifAbsent] is stored and returned.
  ///
  /// Throws an [ArgumentError] when [key] is not a `K`.
  @override
  V operator [](Object? key) {
    if (key is! K) {
      throw ArgumentError.value(key, 'key', 'is not a $K');
    }
    return _map.putIfAbsent(key, ifAbsent);
  }

  @override
  void operator []=(K key, V value) => _map[key] = value;

  @override
  Iterable<K> get keys => _map.keys;

  @override
  int get length => _map.length;

  @override
  bool containsKey(Object? key) => _map.containsKey(key);

  @override
  V? remove(Object? key) => _map.remove(key);

  @override
  void clear() => _map.clear();
}
