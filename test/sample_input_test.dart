import 'dart:async';
import 'dart:io';

import 'package:aoc/aoc.dart';
import 'package:test/test.dart';

/// Day 97: its sample files are written and removed by these tests.
class _SampleDay extends GenericDay<List<int>> {
  _SampleDay() : super(97);

  @override
  List<int> parseInput() => input.getInts();

  @override
  int solvePart1() => parseInput().sum;

  @override
  int solvePart2() => parseInput().length;
}

void main() {
  final sample1 = File(InputUtil.samplePath(97));
  final sample2 = File('./input/aoc97_sample2.txt');

  setUp(() => sample1.createSync(recursive: true));
  tearDown(() {
    for (final file in [sample1, sample2]) {
      if (file.existsSync()) file.deleteSync();
    }
  });

  group('InputUtil.sample', () {
    test('reads input/aocDD_sample.txt', () {
      sample1.writeAsStringSync('1 2 3');
      expect(InputUtil.samplePath(97), './input/aoc97_sample.txt');
      expect(InputUtil.sample(97).getInts(), [1, 2, 3]);
    });

    test('uses the part 1 example for part 2 unless sample2 exists', () {
      sample1.writeAsStringSync('1 2 3');
      expect(InputUtil.sample(97, part: 2).getInts(), [1, 2, 3]);
      sample2.writeAsStringSync('7 8');
      expect(InputUtil.sample(97, part: 2).getInts(), [7, 8]);
      expect(InputUtil.sample(97).getInts(), [1, 2, 3]);
    });

    test('explains a missing or empty sample file', () {
      expect(
        () => InputUtil.sample(97).asString,
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('input/aoc97_sample.txt is missing or empty'),
          ),
        ),
      );
      sample1.deleteSync();
      expect(() => InputUtil.sample(97).asString, throwsStateError);
    });

    test('does not touch the file until it is read', () {
      sample1.deleteSync();
      expect(() => InputUtil.sample(97), returnsNormally);
    });
  });

  group('GenericDay with sample input', () {
    test('useSampleInput switches the input', () {
      sample1.writeAsStringSync('4 5');
      final day = _SampleDay()..useSampleInput();
      expect(day.solvePart1(), 9);
    });

    test('printSolutions(sample: true) runs each part on its example', () {
      sample1.writeAsStringSync('4 5');
      sample2.writeAsStringSync('1 1 1');
      final printed = <String>[];
      runZoned(
        () => _SampleDay().printSolutions(sample: true),
        zoneSpecification: ZoneSpecification(
          print: (_, _, _, line) => printed.add(line),
        ),
      );
      final output = printed.join('\n');
      expect(output, contains('Day 97 (sample)'));
      expect(output, contains('Solution for part one: 9 '));
      expect(output, contains('Solution for part two: 3 '));
    });
  });
}
