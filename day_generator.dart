import 'dart:io';

import 'tool/session_token.dart';

/// Creates the files for a new puzzle day.
///
/// Run `dart run day_generator.dart <day>`, or leave out the day to be asked
/// for it. Add `--year <year>` for an older event. This:
/// * creates `solutions/dayDD.dart` from a template extending `GenericDay`,
/// * creates `test/dayDD_test.dart` with slots for the examples and answers,
/// * adds the new day to `solutions/index.dart`, keeping it sorted,
/// * adds the new day to the `days` list in `main.dart`, in day order,
/// * downloads your puzzle input to `input/aocDD.txt`,
/// * creates an empty `input/aocDD_sample.txt` to paste the puzzle's example
///   into. Run on it with `dart run main.dart --sample`.
///
/// Days can be done in any order, and it is safe to run again for a day you
/// already started: existing solution and test files are never overwritten,
/// and the input is only downloaded when it is missing. Add `--force-input`
/// to download the input again.
///
/// The year defaults to the latest event: this year from December on,
/// otherwise last year. Downloading needs your session token; see
/// `getSessionToken`.
void main(List<String> arguments) async {
  final args = <String>[];
  var year = _latestEventYear(DateTime.now());
  var forceInput = false;
  for (var i = 0; i < arguments.length; i++) {
    final argument = arguments[i];
    if (argument == '--force-input') {
      forceInput = true;
    } else if (argument == '--year' && i + 1 < arguments.length) {
      year = int.parse(arguments[++i]);
    } else if (argument.startsWith('--year=')) {
      year = int.parse(argument.substring('--year='.length));
    } else {
      args.add(argument);
    }
  }

  if (args.length > 1) {
    print('Please call with: <dayNumber> [--year <year>] [--force-input]');
    return;
  }

  String? dayNumber;

  // input through terminal
  if (args.isEmpty) {
    print('Please enter a day for which to generate files');
    final input = stdin.readLineSync();
    if (input == null) {
      print('No input given, exiting');
      return;
    }
    // pad day number to have 2 digits
    dayNumber = int.parse(input).toString().padLeft(2, '0');
    // input from CLI call
  } else {
    dayNumber = int.parse(args[0]).toString().padLeft(2, '0');
  }

  // inform user
  print('Creating day: $dayNumber of $year');

  // Never overwrite a solution or test: going back to a day you started
  // must not lose your work.
  await _createIfMissing(
    'solutions/day$dayNumber.dart',
    () => _dayTemplate(dayNumber!),
  );
  await _createIfMissing(
    'test/day${dayNumber}_test.dart',
    () => _testTemplate(dayNumber!),
  );
  await _addToIndex(File('solutions/index.dart'), 'day$dayNumber.dart');
  await _addToMain(File('main.dart'), dayNumber);

  // Download the input only when it is missing, or when asked to.
  final dataPath = 'input/aoc$dayNumber.txt';
  if (File(dataPath).existsSync() && !forceInput) {
    print('Keeping existing $dataPath (add --force-input to download again)');
  } else {
    await _downloadInput(year, dayNumber, dataPath);
  }

  // An empty file for the puzzle's example, used by the day's tests and by
  // `dart run main.dart --sample`.
  final samplePath = 'input/aoc${dayNumber}_sample.txt';
  await _createIfMissing(samplePath, () => '');
  print('''
Paste the puzzle's example into $samplePath. If part 2 has a different
example, put it in input/aoc${dayNumber}_sample2.txt.''');

  print('All set, Good luck!');
}

/// Writes [path] with [contents] unless the file already exists.
Future<void> _createIfMissing(String path, String Function() contents) async {
  final file = File(path);
  if (file.existsSync()) {
    print('Keeping existing $path');
    return;
  }
  await file.create(recursive: true);
  await file.writeAsString(contents());
  print('Created $path');
}

/// Adds `export '<fileName>';` to [index] if it is missing, and keeps the
/// export lines sorted by day.
Future<void> _addToIndex(File index, String fileName) async {
  final lines = index.readAsLinesSync();
  final header = lines.where((line) => !line.startsWith('export ')).toList();
  final exports = lines.where((line) => line.startsWith('export ')).toSet()
    ..add("export '$fileName';");
  final sorted = exports.toList()..sort();
  final contents = [...header, ...sorted].join('\n');
  await index.writeAsString('$contents\n');
}

/// Adds `DayDD(),` to the `days` list in [main], in day order, unless the
/// day is already listed there. A day that is commented out counts as
/// listed, so a day you turned off stays off.
Future<void> _addToMain(File main, String dayNumber) async {
  final source = main.readAsStringSync();
  // Matches `<GenericDay>[...]` and `<GenericDay<Object?>>[...]`.
  final list = RegExp(
    r'(final days = <GenericDay(?:<[^>]*>)?>\[)([\s\S]*?)(\];)',
  ).firstMatch(source);
  final entry = 'Day$dayNumber()';
  if (list == null) {
    print('Could not find the days list in main.dart; add $entry yourself');
    return;
  }
  final content = list[2]!;
  if (content.contains(entry)) {
    print('Keeping existing $entry in main.dart');
    return;
  }
  // One entry per line, so a new day can go in at the right place.
  final lines = content.contains('\n')
      ? content.split('\n').where((line) => line.trim().isNotEmpty).toList()
      : [
          for (final item in content.split(','))
            if (item.trim().isNotEmpty) '  ${item.trim()},',
        ];
  final day = int.parse(dayNumber);
  final dayPattern = RegExp(r'Day(\d+)\(\)');
  var at = lines.length;
  for (var i = 0; i < lines.length; i++) {
    final match = dayPattern.firstMatch(lines[i]);
    if (match != null && int.parse(match[1]!) > day) {
      at = i;
      break;
    }
  }
  lines.insert(at, '  $entry,');
  final updated = source.replaceRange(
    list.start,
    list.end,
    '${list[1]}\n${lines.join('\n')}\n${list[3]}',
  );
  await main.writeAsString(updated);
  print('Added $entry to main.dart');
}

/// Downloads the puzzle input for [dayNumber] of [year] to [dataPath].
Future<void> _downloadInput(int year, String dayNumber, String dataPath) async {
  final session = getSessionToken();
  print('Loading input from adventofcode.com...');
  // Closed in `finally`: an open client keeps its connection alive, and the
  // program would wait for it to time out before exiting.
  final client = HttpClient();
  try {
    final request = await client.getUrl(
      Uri.parse(
        'https://adventofcode.com/$year/day/${int.parse(dayNumber)}/input',
      ),
    );
    request.cookies.add(Cookie('session', session));
    final response = await request.close();
    if (response.statusCode != 200) {
      await response.drain<void>();
      print('''
Received status code ${response.statusCode} from server.

The puzzle may not be unlocked yet, or you might need to refresh your
session token. You can do so by deleting the file at $sessionTokenPath and
restarting the generator.''');
      return;
    }
    // `input/` may not exist yet: git doesn't keep empty folders.
    final file = await File(dataPath).create(recursive: true);
    await response.pipe(file.openWrite());
    print('Downloaded $dataPath');
  } catch (e) {
    print('Error loading file: $e');
  } finally {
    client.close();
  }
}

/// The year of the most recent Advent of Code event on [now]: puzzles start
/// on 1 December, so before December the latest event is last year's.
int _latestEventYear(DateTime now) =>
    now.month == DateTime.december ? now.year : now.year - 1;

String _dayTemplate(String dayNumber) {
  return '''
import 'package:aoc/aoc.dart';

// GenericDay's type is what parseInput() returns. Change both to fit the
// input, for example GenericDay<List<int>> with input.getInts(), or
// GenericDay<Board<String>> with input.getBoard(). Other parsers:
// getIntsPerLine(), getDigitBoard(), getParagraphLines(), getMatches().
class Day$dayNumber extends GenericDay<List<String>> {
  Day$dayNumber() : super(${int.parse(dayNumber)});

  @override
  List<String> parseInput() {
    return input.getPerLine();
  }

  @override
  int solvePart1() {

    return 0;
  }

  @override
  int solvePart2() {

    return 0;
  }
}
''';
}

String _testTemplate(String day) {
  return '''
// ignore_for_file: unnecessary_null_comparison

import 'package:test/test.dart';

import '../solutions/day$day.dart';

// *******************************************************************
// Fill in the answers below from the puzzle description. The test code
// should not need to change. The puzzle input tests are skipped until their
// answers are filled in; add them once solved to catch regressions.
// *******************************************************************

// The examples are read from input/aoc${day}_sample.txt, and for part 2 from
// input/aoc${day}_sample2.txt when part 2 has its own example. Paste them in
// from the puzzle text.

// How to run, from the project folder:
//
// Tests:
//   dart test test/day${day}_test.dart                          every test
//   dart test test/day${day}_test.dart --name "Example Input"   examples only
//   dart test test/day${day}_test.dart --name "Puzzle Input"    real input only
//   dart test test/day${day}_test.dart --name "Example Input Part 1"
//
// The solution (runs the last day listed in main.dart; add -a for all):
//   dart run main.dart --sample   on the examples
//   dart run main.dart            on your puzzle input

/// The solution for the FIRST PART's example, which is given by the puzzle.
const _exampleSolutionPart1 = 0;

/// The solution for the SECOND PART's example, which is given by the puzzle.
const _exampleSolutionPart2 = 0;

/// The actual solution for the FIRST PART of the puzzle, based on your input.
/// This can only be filled out after you have solved the puzzle and is used
/// for regression testing when refactoring.
/// As long as the variable is `null`, the tests will be skipped.
const _puzzleSolutionPart1 = null;

/// The actual solution for the SECOND PART of the puzzle, based on your input.
/// This can only be filled out after you have solved the puzzle and is used
/// for regression testing when refactoring.
/// As long as the variable is `null`, the tests will be skipped.
const _puzzleSolutionPart2 = null;

void main() {
  group(
    'Day $day - Example Input',
    () {
      test('Part 1', () {
        final day = Day$day()..useSampleInput();
        expect(day.solvePart1(), _exampleSolutionPart1);
      });
      test('Part 2', () {
        final day = Day$day()..useSampleInput(part: 2);
        expect(day.solvePart2(), _exampleSolutionPart2);
      });
    },
  );
  group(
    'Day $day - Puzzle Input',
    () {
      final day = Day$day();
      test(
        'Part 1',
        skip: _puzzleSolutionPart1 == null
            ? 'Skipped because _puzzleSolutionPart1 is null'
            : false,
        () => expect(day.solvePart1(), _puzzleSolutionPart1),
      );
      test(
        'Part 2',
        skip: _puzzleSolutionPart2 == null
            ? 'Skipped because _puzzleSolutionPart2 is null'
            : false,
        () => expect(day.solvePart2(), _puzzleSolutionPart2),
      );
    },
  );
}
''';
}
