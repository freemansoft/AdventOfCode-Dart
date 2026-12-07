// Search terms: examples file, aocDD_examples.txt, example input, sample
// input, several examples, multiple samples, many examples, expected answer,
// example answers, test cases, --sample, >>> part.

import 'dart:io';

/// One example from a day's examples file, `input/aocDD_examples.txt`, with
/// the answer the puzzle gives for it.
///
/// Use it for checking a solution against every example in the puzzle
/// text, however many there are: the generated day test runs one test per
/// example, and `dart run main.dart --sample` prints each result with ✓ or
/// ✗.
///
/// The examples file holds every example for both parts. Each starts with a
/// marker line giving its part and answer, followed by the example exactly
/// as the puzzle shows it:
///
/// ```text
/// Notes above the first marker are ignored.
///
/// >>> part 1: 16
/// obbvb
/// >>> part 1: 11
/// roygbv
/// >>> part 2: 33
/// obbvb
/// >>> part 2
/// an example whose answer isn't known yet; its test is skipped
/// ```
///
/// A marker is a whole line: `>>> part `, the part number, then optionally
/// `:` and the answer. A line that only contains `part 2` somewhere, or
/// starts with `>>>` followed by anything else, is example text. Blank
/// lines inside an example are kept; blank lines at its start and end are
/// dropped, so examples can be spaced apart. An example with no text, such
/// as the empty marker the generator writes, is left out.
class PuzzleExample {
  /// An example for [part], the [number]th for that part in the file.
  const PuzzleExample({
    required this.part,
    required this.number,
    required this.text,
    this.answer,
  });

  /// The part the example is for, usually 1 or 2.
  final int part;

  /// Which example this is for its [part]: 1 for the first in the file.
  final int number;

  /// The example input, exactly as pasted, without a trailing newline.
  final String text;

  /// The expected answer as written after the marker's `:`, or `null` when
  /// none is given yet.
  final String? answer;

  /// A short name such as `Part 1 example 2`, used for test names.
  String get name => 'Part $part example $number';

  /// Whether [result] prints as [answer]. Comparing as text lets one check
  /// work for `int` and `String` answers alike.
  bool isAnswer(Object? result) => answer != null && '$result' == answer;

  /// The examples file for [day]: `input/aocDD_examples.txt`.
  static String path(int day) =>
      './input/aoc${day.toString().padLeft(2, '0')}_examples.txt';

  /// Matches a marker line, capturing the part and the optional answer.
  static final _marker = RegExp(r'^>>> part (\d+)(?::[ \t]*(.*?))?[ \t]*$');

  /// The examples in the examples file for [day], in file order, or an
  /// empty list when the file doesn't exist.
  static List<PuzzleExample> read(int day) {
    final file = File(path(day));
    if (!file.existsSync()) return const [];
    return parse(file.readAsStringSync());
  }

  /// The examples in [contents], the text of an examples file. See
  /// [PuzzleExample] for the format.
  static List<PuzzleExample> parse(String contents) {
    final examples = <PuzzleExample>[];
    final numbers = <int, int>{};
    int? part;
    String? answer;
    var lines = <String>[];

    void finish() {
      final currentPart = part;
      if (currentPart == null) return;
      final start = lines.indexWhere((line) => line.isNotEmpty);
      if (start == -1) return;
      final end = lines.lastIndexWhere((line) => line.isNotEmpty) + 1;
      final number = numbers[currentPart] = (numbers[currentPart] ?? 0) + 1;
      examples.add(
        PuzzleExample(
          part: currentPart,
          number: number,
          text: lines.sublist(start, end).join('\n'),
          answer: answer,
        ),
      );
    }

    for (final raw in contents.split('\n')) {
      final line = raw.endsWith('\r') ? raw.substring(0, raw.length - 1) : raw;
      final match = _marker.firstMatch(line);
      if (match == null) {
        lines.add(line);
        continue;
      }
      finish();
      part = int.parse(match[1]!);
      final given = match[2];
      answer = given == null || given.isEmpty ? null : given;
      lines = [];
    }
    finish();
    return examples;
  }

  @override
  String toString() => '$name${answer == null ? '' : ' = $answer'}';
}
