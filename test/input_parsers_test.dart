import 'package:aoc/aoc.dart';
import 'package:test/test.dart';

void main() {
  group('extractIntsPerLine', () {
    test('keeps each line’s numbers together', () {
      expect(extractIntsPerLine(['p=0,4 v=3,-3', 'x 7', 'none']), [
        [0, 4, 3, -3],
        [7],
        <int>[],
      ]);
    });

    test('can treat dashes as separators', () {
      expect(extractIntsPerLine(['3-7'], negatives: false), [
        [3, 7],
      ]);
    });
  });

  group('matchEachLine', () {
    final pattern = RegExp(r'(?<name>\w+) has rate=(\d+)');

    test('returns one match per line with its groups', () {
      final matches = matchEachLine([
        'AA has rate=0',
        'BB has rate=13',
      ], pattern);
      expect([for (final m in matches) m.namedGroup('name')], ['AA', 'BB']);
      expect([for (final m in matches) int.parse(m[2]!)], [0, 13]);
    });

    test('names the first line that does not match', () {
      expect(
        () => matchEachLine(['AA has rate=0', 'oops'], pattern),
        throwsA(
          isA<FormatException>()
              .having((e) => e.message, 'message', contains('Line 2'))
              .having((e) => e.source, 'source', 'oops'),
        ),
      );
    });
  });

  group('boardFromLines', () {
    test('makes one square per character', () {
      final board = boardFromLines(['#.#', '..S']);
      expect(board.boardWidth, 3);
      expect(board.boardHeight, 2);
      expect(board.positionsOf('S'), [
        const AbsoluteCoordinate(row: 1, col: 2),
      ]);
    });

    test('rejects empty input and ragged rows', () {
      expect(() => boardFromLines([]), throwsFormatException);
      expect(() => boardFromLines(['']), throwsFormatException);
      expect(
        () => boardFromLines(['###', '##']),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('Row 1 has 2 squares'),
          ),
        ),
      );
    });
  });

  group('digitBoardFromLines', () {
    test('reads single digits', () {
      final board = digitBoardFromLines(['012', '987']);
      expect(board.getRow(1), [9, 8, 7]);
      expect(board.maxValue, 9);
    });

    test('replaces or rejects characters that are not digits', () {
      expect(digitBoardFromLines(['1.3'], unparsableValue: -1).getRow(0), [
        1,
        -1,
        3,
      ]);
      expect(() => digitBoardFromLines(['1.3']), throwsFormatException);
    });
  });

  group('InputUtil parsers', () {
    test('getIntsPerLine and getMatches work on the input lines', () {
      final input = InputUtil.fromMultiLineString('a=1,b=2\na=3,b=-4\n');
      expect(input.getIntsPerLine(), [
        [1, 2],
        [3, -4],
      ]);
      final matches = input.getMatches(RegExp(r'a=(\d+)'));
      expect([for (final m in matches) m[1]], ['1', '3']);
    });

    test('getBoard and getDigitBoard build boards', () {
      expect(
        InputUtil.fromMultiLineString('ab\ncd\n').getBoard().getColumn(1),
        ['b', 'd'],
      );
      expect(
        InputUtil.fromMultiLineString('12\n34').getDigitBoard().minValue,
        1,
      );
    });
  });
}
