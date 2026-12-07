import 'dart:async';
import 'dart:io';

import 'package:aoc/aoc.dart';
import 'package:test/test.dart';

/// Day 96: its examples file is written and removed by these tests.
class _ExampleDay extends GenericDay<List<int>> {
  _ExampleDay() : super(96);

  @override
  List<int> parseInput() => input.getInts();

  @override
  int solvePart1() => parseInput().sum;

  @override
  int solvePart2() => parseInput().length;
}

/// The parts, numbers, answers and texts of [examples], for comparing.
List<(int, int, String?, String)> _summary(List<PuzzleExample> examples) => [
  for (final e in examples) (e.part, e.number, e.answer, e.text),
];

/// What [day] prints for `printSolutions(sample: true)`.
String _printedSample(GenericDay<Object?> day) {
  final printed = <String>[];
  runZoned(
    () => day.printSolutions(sample: true),
    zoneSpecification: ZoneSpecification(
      print: (_, _, _, line) => printed.add(line),
    ),
  );
  return printed.join('\n');
}

void main() {
  group('PuzzleExample.parse', () {
    test('splits on marker lines, numbering each part', () {
      const contents = '''
>>> part 1: 16
obbvb
>>> part 1: 11
roygbv
>>> part 2: 33
obbvb''';
      expect(_summary(PuzzleExample.parse(contents)), [
        (1, 1, '16', 'obbvb'),
        (1, 2, '11', 'roygbv'),
        (2, 1, '33', 'obbvb'),
      ]);
    });

    test('ignores notes above the first marker', () {
      const contents = '''
Notes about the examples.
They can mention part 2 freely.

>>> part 1: 7
1 2 4''';
      expect(_summary(PuzzleExample.parse(contents)), [(1, 1, '7', '1 2 4')]);
    });

    test('a marker without an answer gives a null answer', () {
      const contents = '''
>>> part 1
a
>>> part 1:
b
>>> part 1:
c''';
      expect(PuzzleExample.parse(contents).map((e) => e.answer), [
        null,
        null,
        null,
      ]);
    });

    test('keeps text answers and trims spaces around them', () {
      const contents = '''
>>> part 2:   co,de,ka,ta
kh-tc''';
      expect(PuzzleExample.parse(contents).single.answer, 'co,de,ka,ta');
    });

    test('keeps blank lines inside an example, drops them at its ends', () {
      const contents = '''
>>> part 1: 3

#..
...

..#

>>> part 1: 1
x
''';
      final examples = PuzzleExample.parse(contents);
      expect(examples.first.text, '#..\n...\n\n..#');
      expect(examples.last.text, 'x');
    });

    test('keeps spaces at the start and end of lines', () {
      const contents = '>>> part 1: 1\n    [D]    \n[N] [C]    ';
      expect(
        PuzzleExample.parse(contents).single.text,
        '    [D]    \n[N] [C]    ',
      );
    });

    test('only whole marker lines count as markers', () {
      const contents = '''
>>> part 1: 5
the part 2 of the machine
>>>vv<^
>>> parts 2: 4
 >>> part 2: 4
>>> part two: 4''';
      final example = PuzzleExample.parse(contents).single;
      expect(example.text.split('\n'), hasLength(5));
    });

    test('handles Windows line endings', () {
      const contents = '>>> part 1: 2\r\nab\r\ncd\r\n>>> part 2: 9\r\nef\r\n';
      expect(_summary(PuzzleExample.parse(contents)), [
        (1, 1, '2', 'ab\ncd'),
        (2, 1, '9', 'ef'),
      ]);
    });

    test('leaves out examples with no text', () {
      expect(PuzzleExample.parse('notes\n\n>>> part 1:\n'), isEmpty);
      expect(PuzzleExample.parse('>>> part 1: 3\n\n>>> part 2: 4\nx'), [
        isA<PuzzleExample>().having((e) => e.name, 'name', 'Part 2 example 1'),
      ]);
      expect(PuzzleExample.parse(''), isEmpty);
    });
  });

  group('PuzzleExample', () {
    test('isAnswer compares as text', () {
      const example = PuzzleExample(part: 1, number: 1, text: 'x', answer: '5');
      expect(example.isAnswer(5), isTrue);
      expect(example.isAnswer('5'), isTrue);
      expect(example.isAnswer(6), isFalse);
      const unknown = PuzzleExample(part: 1, number: 1, text: 'x');
      expect(unknown.isAnswer(5), isFalse);
    });

    test('name and toString', () {
      const example = PuzzleExample(part: 2, number: 3, text: 'x', answer: '9');
      expect(example.name, 'Part 2 example 3');
      expect('$example', 'Part 2 example 3 = 9');
    });

    test('path is input/aocDD_examples.txt', () {
      expect(PuzzleExample.path(3), './input/aoc03_examples.txt');
      expect(PuzzleExample.path(12), './input/aoc12_examples.txt');
    });
  });

  group('GenericDay with an examples file', () {
    final file = File(PuzzleExample.path(96));

    setUp(() => file.createSync(recursive: true));
    tearDown(() {
      if (file.existsSync()) file.deleteSync();
    });

    test('examples reads the file, or is empty without one', () {
      file.writeAsStringSync('>>> part 1: 6\n1 2 3\n>>> part 2: 2\n5 5\n');
      expect(_summary(_ExampleDay().examples), [
        (1, 1, '6', '1 2 3'),
        (2, 1, '2', '5 5'),
      ]);
      file.deleteSync();
      expect(_ExampleDay().examples, isEmpty);
    });

    test('useExample and solvePart run one example', () {
      file.writeAsStringSync('>>> part 1: 6\n1 2 3\n>>> part 2: 2\n5 5\n');
      for (final example in _ExampleDay().examples) {
        final day = _ExampleDay()..useExample(example);
        expect(example.isAnswer(day.solvePart(example.part)), isTrue);
      }
    });

    test('solvePart rejects parts other than 1 and 2', () {
      expect(() => _ExampleDay().solvePart(3), throwsArgumentError);
    });

    test('printSolutions(sample: true) checks every example', () {
      file.writeAsStringSync('''
>>> part 1: 6
1 2 3
>>> part 1: 99
4
>>> part 2: 2
5 5
>>> part 2
1 1 1
''');
      final output = _printedSample(_ExampleDay());
      expect(output, contains('Day 96 (examples)'));
      expect(output, contains('Part 1 example 1: 6 ✓'));
      expect(output, contains('Part 1 example 2: 4 ✗ expected 99'));
      expect(output, contains('Part 2 example 1: 2 ✓'));
      expect(output, contains('Part 2 example 2: 3 (no answer given)'));
    });
  });
}
