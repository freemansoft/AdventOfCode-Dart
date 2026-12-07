// Finding where a repeating simulation starts to loop, and jumping ahead.

import 'package:aoc/src/iterables/sequences.dart';

Object? _identity<T>(T state) => state;

/// Where [states] first starts repeating: `start` is the index where the
/// repeated state was first seen, and `length` is how many steps the loop
/// takes to come back to it.
///
/// ```dart
/// findCycle([5, 1, 2, 3, 1, 2, 3]); // (start: 1, length: 3)
/// ```
///
/// States are compared with `==` and `hashCode`. When a state is a mutable
/// object such as a board, pass [key] to turn it into something with value
/// equality, for example `key: (board) => board.toString()`.
///
/// Returns `null` when [states] ends without repeating. [states] may be
/// endless, such as `iterate(seed, next)`, but then it must repeat at some
/// point or this never returns.
({int start, int length})? findCycle<T>(
  Iterable<T> states, {
  Object? Function(T state)? key,
}) {
  final keyOf = key ?? _identity;
  final firstSeen = <Object?, int>{};
  var index = 0;
  for (final state in states) {
    final stateKey = keyOf(state);
    final start = firstSeen[stateKey];
    if (start != null) return (start: start, length: index - start);
    firstSeen[stateKey] = index;
    index++;
  }
  return null;
}

/// The state reached from [seed] after applying [next] [steps] times.
///
/// Once a state repeats, the rest of the steps go round the same loop, so
/// this skips straight to the answer. A billion spin cycles of a board only
/// costs as many steps as it takes to see a repeat:
///
/// ```dart
/// final board = stateAfter(start, spin, 1000000000,
///     key: (board) => board.toString());
/// ```
///
/// [key] works as in [findCycle]. Every state is kept until the loop is
/// found, so [next] must return a new state rather than change the one it
/// was given. `steps` of 0 gives [seed]. Throws an [ArgumentError] when
/// [steps] is negative.
T stateAfter<T>(
  T seed,
  T Function(T state) next,
  int steps, {
  Object? Function(T state)? key,
}) {
  if (steps < 0) throw ArgumentError.value(steps, 'steps', 'is negative');
  final keyOf = key ?? _identity;
  final firstSeen = <Object?, int>{};
  final history = <T>[];
  for (final state in iterate(seed, next)) {
    final index = history.length;
    if (index == steps) return state;
    final stateKey = keyOf(state);
    final start = firstSeen[stateKey];
    if (start != null) {
      return history[start + (steps - start) % (index - start)];
    }
    firstSeen[stateKey] = index;
    history.add(state);
  }
  throw StateError('unreachable: iterate never ends');
}
