// Search terms: solution, solver, day, part 1, part 2, solve, runner,
// timing, print answers, example input, sample input, --sample, test,
// input file, template, examples file, several examples, solvePart.

import 'package:aoc/src/runner/input_util.dart';
import 'package:aoc/src/runner/puzzle_example.dart';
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

  /// Returns the answer to [part], 1 or 2, by calling [solvePart1] or
  /// [solvePart2]. Throws an [ArgumentError] for any other part.
  ///
  /// Use it when the part is data, such as [PuzzleExample.part].
  Object solvePart(int part) => switch (part) {
    1 => solvePart1(),
    2 => solvePart2(),
    _ => throw ArgumentError.value(part, 'part', 'must be 1 or 2'),
  };

  /// The examples for this day from `input/aocDD_examples.txt`, or an empty
  /// list when the file doesn't exist. See [PuzzleExample].
  List<PuzzleExample> get examples => PuzzleExample.read(day);

  /// Switches the input to [example]'s text. Follow it with
  /// `solvePart(example.part)` to check the answer:
  ///
  /// ```dart
  /// for (final example in Day03().examples) {
  ///   final day = Day03()..useExample(example);
  ///   print(example.isAnswer(day.solvePart(example.part)));
  /// }
  /// ```
  void useExample(PuzzleExample example) =>
      input = InputUtil.fromMultiLineString(example.text);

  /// Switches to the example input in `input/aocDD_sample.txt`, or for
  /// [part] 2 `input/aocDD_sample2.txt` when it exists. See
  /// [InputUtil.sample].
  ///
  /// Use it for days set up with one example file per part. Days generated
  /// now get `input/aocDD_examples.txt` instead, which holds any number of
  /// examples; see [examples] and [useExample].
  void useSampleInput({int part = 1}) =>
      input = InputUtil.sample(day, part: part);

  /// Solves both parts and prints each answer with the time it took.
  ///
  /// With [sample], it runs on the examples instead of the real input: every
  /// example in `input/aocDD_examples.txt`, each printed with ✓ or ✗ against
  /// its answer, or for a day without that file, each part's sample file;
  /// see [useSampleInput].
  void printSolutions({bool sample = false}) {
    if (sample) {
      final examples = this.examples;
      if (examples.isNotEmpty) {
        _printExamples(examples);
        return;
      }
    }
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

  void _printExamples(List<PuzzleExample> examples) {
    print('-------------------------');
    print('         Day $day (examples)        ');
    for (final example in examples) {
      useExample(example);
      final (solution, duration) = _solveAndTrackTime(
        () => solvePart(example.part),
      );
      final check = example.answer == null
          ? '(no answer given)'
          : example.isAnswer(solution)
          ? '✓'
          : '✗ expected ${example.answer}';
      print(
        '${example.name}: $solution $check - Took '
        '${duration.inMilliseconds} milliseconds',
      );
    }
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
