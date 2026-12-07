// Search terms: input file, read input, puzzle input, example input, sample
// input, sample file, aocDD_sample.txt, test input, lines, words, numbers,
// integers, numbers per line, paragraphs, blank line, split, comma separated,
// regex, capture groups, grid of characters, digit grid, board, map, maze.

import 'dart:io';

import 'package:aoc/src/grid/board.dart';
import 'package:aoc/src/grid/board_parsing.dart';
import 'package:aoc/src/parsing/text.dart';

/// The puzzle input for one day, with helpers for splitting it up.
///
/// Use it for reading any day's input file, or the example input in tests,
/// and splitting it into lines, words, numbers, paragraphs or a grid.
///
/// Reads `input/aocDD.txt`, where `DD` is the two digit day number, or with
/// [InputUtil.sample] the puzzle's example from `input/aocDD_sample.txt`.
/// Tests can also pass an example directly with
/// [InputUtil.fromMultiLineString].
class InputUtil {
  /// The input for [day], read from `input/aocDD.txt` the first time it is
  /// used.
  ///
  /// Creating one never touches the file, so a test can replace the input
  /// with an example even when the input file is missing. A missing file
  /// throws a `PathNotFoundException` only when the input is actually read.
  InputUtil(int day) : _path = (() => inputPath(day));

  /// The example input for [day], read from `input/aocDD_sample.txt` the
  /// first time it is used.
  ///
  /// Use it for running a solution on the small example from the puzzle
  /// text instead of the real input, without copying files back and forth.
  /// Paste the example into the sample file once; the generator creates it
  /// empty.
  ///
  /// For [part] 2, reads `input/aocDD_sample2.txt` when it exists, for
  /// puzzles whose second part has its own example, and otherwise the same
  /// file as part 1. Reading throws a [StateError] naming the file when it
  /// is missing or empty.
  InputUtil.sample(int day, {int part = 1})
    : _path = (() => samplePath(day, part: part)),
      _isSample = true;

  /// The input given directly as [input], usually the example from the
  /// puzzle text, for tests.
  ///
  /// Example:
  /// ```dart
  /// final input = InputUtil.fromMultiLineString('''
  /// two1nine
  /// eightwothree
  /// abcone2threexyz
  /// xtwone3four
  /// 4nineeightseven2
  /// zoneight234
  /// 7pqrstsixteen''');
  /// final lines = input.getPerLine();
  /// ```
  InputUtil.fromMultiLineString(String input)
    : _path = null,
      _inputAsString = input;

  /// Finds the file to read, or `null` when built from a string. Called
  /// only when the input is first read.
  final String Function()? _path;

  /// Whether this reads an example file rather than the real input.
  bool _isSample = false;

  // Filled in on first use.
  String? _inputAsString;
  List<String>? _inputAsList;

  /// The real input file for [day]: `input/aocDD.txt`.
  static String inputPath(int day) => './input/aoc${_twoDigits(day)}.txt';

  /// The example input file for [day]: `input/aocDD_sample.txt`, or for
  /// [part] 2 `input/aocDD_sample2.txt` when that file exists.
  static String samplePath(int day, {int part = 1}) {
    final base = './input/aoc${_twoDigits(day)}_sample';
    if (part == 2 && File('${base}2.txt').existsSync()) return '${base}2.txt';
    return '$base.txt';
  }

  static String _twoDigits(int day) => day.toString().padLeft(2, '0');

  /// Returns input as one String.
  String get asString => _inputAsString ??= _read(_path!());

  String _read(String path) {
    final file = File(path);
    if (_isSample && (!file.existsSync() || file.readAsStringSync().isEmpty)) {
      throw StateError(
        '$path is missing or empty: paste the example from the puzzle '
        'into it',
      );
    }
    return file.readAsStringSync();
  }

  /// Reads the entire input contents as lines of text. See [splitLines].
  List<String> getPerLine() => _inputAsList ??= splitLines(asString);

  /// Splits the input on any run of spaces, tabs or newlines, ignoring
  /// whitespace at the start and end. Empty input gives an empty list.
  /// See [splitWords].
  List<String> getPerWhitespace() => splitWords(asString);

  /// Every whole number in the input. See [extractInts].
  ///
  /// Use it when the numbers are all that matter, such as the button moves
  /// and prize positions of 2024 day 13.
  List<int> getInts({bool negatives = true}) =>
      extractInts(asString, negatives: negatives);

  /// Every whole number on each line, as one list per line. See
  /// [extractIntsPerLine].
  List<List<int>> getIntsPerLine({bool negatives = true}) =>
      extractIntsPerLine(getPerLine(), negatives: negatives);

  /// The match of [pattern] against each line. Throws a [FormatException]
  /// naming the first line that doesn't match. See [matchEachLine].
  List<RegExpMatch> getMatches(RegExp pattern) =>
      matchEachLine(getPerLine(), pattern);

  /// The input as a board of characters, one square per character. See
  /// [boardFromLines].
  Board<String> getBoard() => boardFromLines(getPerLine());

  /// The input as a board of single digits. See [digitBoardFromLines].
  Board<int> getDigitBoard({int? unparsableValue}) =>
      digitBoardFromLines(getPerLine(), unparsableValue: unparsableValue);

  /// Splits the input String by given pattern.
  ///
  /// Use it for one line of comma separated values, such as the
  /// initialization steps of 2023 day 15. The last piece keeps any newline
  /// at the end of the input.
  List<String> getBy(String pattern) {
    return asString.split(pattern);
  }

  /// Groups the input lines into paragraphs separated by blank lines.
  /// See [splitParagraphs].
  ///
  /// Use it for two part inputs split by a blank line, such as the ordering
  /// rules then updates of 2024 day 5.
  List<List<String>> getParagraphLines() => splitParagraphs(getPerLine());

  /// Turns [lines] into a grid of values. Same as [splitCells].
  List<List<T>> perLineToCells<T>(
    List<String> lines,
    String splitChars,
    T Function(String key) theFunc,
  ) => splitCells(lines, splitChars, theFunc);
}
