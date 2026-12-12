// Search terms: parse, parsing, split lines, lines, paragraphs, blank line,
// sections, words, whitespace, numbers, integers, ints, numbers per line,
// regex, regular expression, re.findall, re.match, capture groups, pattern,
// grid of characters, digits, 2D list, matrix, brackets, square brackets,
// parentheses, braces, quotes, tokens, between delimiters.

import 'dart:convert';

/// The lines of [text].
///
/// Use it for inputs with one record per line (split lines), which is most
/// puzzles.
///
/// Accepts `\n` and `\r\n` line endings. A newline at the very end does not
/// add an empty last line, matching how the input file is read.
List<String> splitLines(String text) => LineSplitter.split(text).toList();

/// Groups [lines] into paragraphs separated by blank lines.
///
/// Use it for inputs split into sections by blank lines, such as the
/// ordering rules then updates of 2024 day 5, or each elf's calories in
/// 2022 day 1.
///
/// Each inner list holds the lines of one paragraph. Every blank line ends
/// the current paragraph, so two blank lines in a row give an empty
/// paragraph. A paragraph still open at the end is kept only when it has
/// lines.
List<List<String>> splitParagraphs(Iterable<String> lines) {
  final paragraphs = <List<String>>[];
  var paragraph = <String>[];
  for (final line in lines) {
    if (line.isNotEmpty) {
      paragraph.add(line);
    } else {
      paragraphs.add(paragraph);
      paragraph = <String>[];
    }
  }
  if (paragraph.isNotEmpty) {
    paragraphs.add(paragraph);
  }
  return paragraphs;
}

final _whitespace = RegExp(r'\s+');

/// Every word in [text], splitting on any run of spaces, tabs or newlines.
///
/// Use it for space separated words and numbers, such as a hand and its bid
/// on each line of 2023 day 7.
///
/// Whitespace at the start and end is ignored, so blank text gives an empty
/// list.
List<String> splitWords(String text) {
  final trimmed = text.trim();
  return trimmed.isEmpty ? [] : trimmed.split(_whitespace);
}

final _signedInt = RegExp(r'-?\d+');
final _unsignedInt = RegExp(r'\d+');

/// Every whole number in [text], ignoring everything between them.
///
/// Use it for pulling numbers (integers, ints) out of text, such as robot
/// positions and velocities in 2024 day 14, or section ranges like
/// `2-4,6-8` in 2022 day 4 with [negatives] set to `false`.
///
/// `extractInts('p=0,4 v=3,-3')` is `[0, 4, 3, -3]`.
///
/// A `-` directly before a digit makes the number negative. Set
/// [negatives] to `false` when `-` is a separator, as in the range `3-7`:
/// `extractInts('3-7', negatives: false)` is `[3, 7]` where the default
/// would give `[3, -7]`.
List<int> extractInts(String text, {bool negatives = true}) =>
    (negatives ? _signedInt : _unsignedInt)
        .allMatches(text)
        .map((match) => int.parse(match[0]!))
        .toList();

/// Turns [lines] into a grid of values.
///
/// Use it for grids of characters or digits (2D list, matrix, map), such as
/// the tree heights of 2022 day 8.
///
/// Splits each line on [separator] and converts every piece with [convert].
/// Use `''` as [separator] for one cell per character, or `' '` for space
/// separated numbers. The result can be passed to `Board(field: ...)`.
///
/// `splitCells(['12', '34'], '', int.parse)` is `[[1, 2], [3, 4]]`.
List<List<T>> splitCells<T>(
  Iterable<String> lines,
  String separator,
  T Function(String cell) convert,
) => [for (final line in lines) line.split(separator).map(convert).toList()];

/// Every whole number on each of [lines], as one list per line.
///
/// `extractIntsPerLine(['p=0,4 v=3,-3', 'x 7'])` is
/// `[[0, 4, 3, -3], [7]]`. [negatives] works as in [extractInts].
///
/// Use it for inputs with several numbers per line that belong together,
/// such as robot positions and velocities (2024 day 14), calibration
/// equations (2024 day 7) or reports of levels (2024 day 2), where
/// [extractInts] on the whole text would run every line together.
List<List<int>> extractIntsPerLine(
  Iterable<String> lines, {
  bool negatives = true,
}) => [for (final line in lines) extractInts(line, negatives: negatives)];

/// The text inside each pair of brackets in [text], in order.
///
/// `extractBracketed('[3] [1-9]')` is `['3', '1-9']`. Pass [open] and
/// [close] for other brackets:
/// `extractBracketed('pbga (66)', open: '(', close: ')')` is `['66']`.
/// They can be the same, such as `'"'` for quoted text, and longer than
/// one character.
///
/// Use it for tokens wrapped in brackets, such as the sequences inside
/// `[...]` in IPv7 addresses (2016 day 7) or the program weights in
/// `(...)` (2017 day 7).
///
/// Text outside brackets is ignored, and empty brackets give an empty
/// string. Brackets don't nest: each token runs from an [open] to the next
/// [close], so `'[a [b] c]'` gives `['a [b']`. An [open] with no [close]
/// after it is ignored. Throws an [ArgumentError] if [open] or [close] is
/// empty.
List<String> extractBracketed(
  String text, {
  String open = '[',
  String close = ']',
}) {
  if (open.isEmpty) throw ArgumentError.value(open, 'open', 'is empty');
  if (close.isEmpty) throw ArgumentError.value(close, 'close', 'is empty');
  final pattern = RegExp(
    '${RegExp.escape(open)}(.*?)${RegExp.escape(close)}',
    dotAll: true,
  );
  return [for (final match in pattern.allMatches(text)) match[1]!];
}

/// The match of [pattern] against each of [lines], in order.
///
/// Read the pieces with `match[1]`, `match[2]` and so on, or with
/// `match.namedGroup('name')` for `(?<name>...)` groups. Throws a
/// [FormatException] naming the first line that doesn't match, so a pattern
/// that misses an unusual line fails loudly instead of skipping it.
///
/// ```dart
/// final pattern = RegExp(r'Valve (\w+) has flow rate=(\d+)');
/// for (final match in matchEachLine(lines, pattern)) {
///   print('${match[1]} ${int.parse(match[2]!)}');
/// }
/// ```
///
/// Use it for regex parsing of structured lines with words and numbers in
/// fixed places, such as valves and their tunnels (2022 day 16), monkeys
/// shouting operations (2022 day 21) or workflow rules (2023 day 19).
List<RegExpMatch> matchEachLine(Iterable<String> lines, RegExp pattern) {
  final matches = <RegExpMatch>[];
  var lineNumber = 0;
  for (final line in lines) {
    lineNumber++;
    final match = pattern.firstMatch(line);
    if (match == null) {
      throw FormatException(
        'Line $lineNumber does not match ${pattern.pattern}',
        line,
      );
    }
    matches.add(match);
  }
  return matches;
}
