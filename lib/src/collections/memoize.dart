// Caching the results of a slow function.
// Search terms: memoize, memoization, cache, caching, dynamic programming,
// DP, recursion, recursive count, count arrangements, count ways, lru_cache.

/// A version of [function] that remembers its answers.
///
/// The first call with an argument runs [function] and saves the result;
/// later calls with an equal argument return the saved result. This turns
/// a recursive count that would take forever into one that finishes at
/// once.
///
/// Use it for recursion or dynamic programming (DP) that counts arrangements
/// or ways when the same sub-problem comes up again and again, such as
/// 2023 day 12 (arrangements of damaged springs), 2024 day 11 (stones after
/// 75 blinks) and 2024 day 19 (ways to make each towel design).
///
/// For a recursive function, declare the variable first so the body can
/// call the memoized version of itself:
///
/// ```dart
/// late final int Function((String, int)) count;
/// count = memoize(((String, int) key) {
///   final (pattern, start) = key;
///   if (start == pattern.length) return 1;
///   return count((pattern, start + 1)) + count((pattern, start + 2));
/// });
/// ```
///
/// Pass several values as one record, as above. The argument is used as a
/// map key, so it needs value equality: records, strings and ints work, but
/// two `List`s with the same items are different keys. Join a list into a
/// string or turn it into a record first.
///
/// The cache keeps every result for as long as the returned function is in
/// use, so make a new memoized function for each input.
R Function(A argument) memoize<A, R>(R Function(A argument) function) {
  final cache = <A, R>{};
  return (argument) {
    if (cache.containsKey(argument)) return cache[argument] as R;
    final result = function(argument);
    cache[argument] = result;
    return result;
  };
}
