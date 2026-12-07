// Search terms: solution, solver, day, part 1, part 2, solve, runner,
// timing, print answers, example input, sample input, --sample, test,
// input file, template.

import 'package:aoc/src/runner/input_util.dart';
import 'package:meta/meta.dart';
import 'package:timing/timing.dart';

/// A solver for one part of a puzzle.
typedef SolveFunction = Object Function();

/// An answer and how long it took to compute.
typedef SolutionWithDuration = (Object, Duration);

/// Provides the [InputUtil] for given day and a [printSolutions] method to show
/// the puzzle solutions for given day.
///
/// Use it as the base of every day's solution: it reads the input file, lets
/// tests swap in the example input, and prints timed answers to part 1 and
/// part 2.
///
/// Each `solutions/dayDD.dart` extends this and fills in [parseInput],
/// [solvePart1] and [solvePart2]. Answers are usually `int`; a puzzle with
/// a text answer, such as `co,de,ka,ta`, can declare `String solvePart2()`
/// instead.
///
/// [T] is the type [parseInput] returns, such as `List<int>` or
/// `Board<String>`, so the solve methods get a typed value:
/// `class Day01 extends GenericDay<List<int>>`.
abstract class GenericDay<T> {
  /// Uses the input for [day] from `input/aocDD.txt`, read the first time
  /// it is needed.
  GenericDay(this.day) : input = InputUtil(day);

  /// The puzzle day, 1 to 25.
  final int day;

  /// The puzzle input. Tests replace it with [inputForTesting].
  InputUtil input;

  /// Replaces the puzzle input with [example], usually the sample from the
  /// puzzle text. Only for tests.
  @visibleForTesting
  // ignore: avoid_setters_without_getters
  set inputForTesting(String example) =>
      input = InputUtil.fromMultiLineString(example);

  /// Converts [input] into the structure the solution needs, as a [T].
  ///
  /// Both parts usually call it, so the parsing is written once and can be
  /// tested on its own. Pick the `InputUtil` parser that fits the input,
  /// such as `input.getInts()`, `input.getIntsPerLine()`, `input.getBoard()`,
  /// `input.getDigitBoard()`, `input.getParagraphLines()` or
  /// `input.getMatches(RegExp(...))`.
  ///
  /// Overriding it is optional: a day that parses inside its solve methods
  /// can leave it out. Calling it without overriding it throws an
  /// [UnimplementedError].
  T parseInput() => throw UnimplementedError(
    'Day $day has no parseInput(); override it or parse in the solve '
    'methods',
  );

  /// Returns the answer to part 1, usually an `int` but any value that
  /// prints as the answer works, such as a `String`.
  Object solvePart1();

  /// Returns the answer to part 2. See [solvePart1].
  Object solvePart2();

  /// Switches to the example input in `input/aocDD_sample.txt`, or for
  /// [part] 2 `input/aocDD_sample2.txt` when it exists. See
  /// [InputUtil.sample].
  ///
  /// Use it for checking a solution against the puzzle's example, in a test
  /// or with `dart run main.dart --sample`.
  void useSampleInput({int part = 1}) =>
      input = InputUtil.sample(day, part: part);

  /// Solves both parts and prints each answer with the time it took.
  ///
  /// With [sample], each part runs on its example file instead of the real
  /// input; see [useSampleInput].
  void printSolutions({bool sample = false}) {
    if (sample) useSampleInput();
    final result1 = _solveAndTrackTime(solvePart1);
    if (sample) useSampleInput(part: 2);
    final result2 = _solveAndTrackTime(solvePart2);

    print('-------------------------');
    print('         Day $day${sample ? ' (sample)' : ''}        ');
    print('Solution for part one: ${_formatResult(result1)}');
    print('Solution for part two: ${_formatResult(result2)}');
    print('\n');
  }

  SolutionWithDuration _solveAndTrackTime(SolveFunction solve) {
    final tracker = SyncTimeTracker();
    late final Object solution;
    tracker.track(() => solution = solve());
    return (solution, tracker.duration);
  }

  String _formatResult(SolutionWithDuration result) {
    final (solution, duration) = result;
    return '$solution - Took ${duration.inMilliseconds} milliseconds';
  }
}
