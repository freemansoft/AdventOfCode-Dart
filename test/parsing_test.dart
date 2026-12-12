import 'package:aoc/parsing.dart';
import 'package:test/test.dart';

void main() {
  group('splitLines', () {
    test('ignores one trailing newline and accepts CRLF', () {
      expect(splitLines('a\r\nb\n'), ['a', 'b']);
    });

    test('keeps blank lines in the middle', () {
      expect(splitLines('a\n\nb'), ['a', '', 'b']);
    });
  });

  group('splitParagraphs', () {
    test('groups lines between blank lines', () {
      expect(splitParagraphs(['a', 'b', '', 'c']), [
        ['a', 'b'],
        ['c'],
      ]);
    });

    test('does not add an empty paragraph for a trailing blank line', () {
      expect(splitParagraphs(['a', '']), [
        ['a'],
      ]);
    });
  });

  group('splitWords', () {
    test('splits on any run of whitespace', () {
      expect(splitWords('  1 2\t 3\n\n4  '), ['1', '2', '3', '4']);
    });

    test('gives no words for blank text', () {
      expect(splitWords(' \n '), equals(<String>[]));
    });
  });

  group('extractInts', () {
    test('finds signed numbers among other text', () {
      expect(extractInts('p=0,4 v=3,-3'), [0, 4, 3, -3]);
    });

    test('treats dashes as separators when negatives is false', () {
      expect(extractInts('3-7 10-12', negatives: false), [3, 7, 10, 12]);
      expect(extractInts('3-7'), [3, -7]);
    });

    test('gives no numbers for text without digits', () {
      expect(extractInts('abc'), equals(<int>[]));
    });
  });

  group('extractBracketed', () {
    test('gives the text inside each pair of square brackets', () {
      expect(extractBracketed('[3] [1-9]'), ['3', '1-9']);
      expect(extractBracketed('[0->9] [oct] [*6] [/2]'), [
        '0->9',
        'oct',
        '*6',
        '/2',
      ]);
    });

    test('finds the bracketed sequences of 2016 day 7', () {
      expect(extractBracketed('abba[mnop]qrst'), ['mnop']);
      expect(extractBracketed('aaaa[qwer]tyui[zxcv]ab'), ['qwer', 'zxcv']);
    });

    test('takes other brackets, such as the weights of 2017 day 7', () {
      const line = 'fwft (72) -> ktlj, cntj, xhth';
      expect(extractBracketed(line, open: '(', close: ')'), ['72']);
      expect(extractBracketed('{a} {bc}', open: '{', close: '}'), ['a', 'bc']);
    });

    test('pairs up a delimiter used for both ends, such as quotes', () {
      expect(extractBracketed('say "hi" and "bye"', open: '"', close: '"'), [
        'hi',
        'bye',
      ]);
    });

    test('takes delimiters longer than one character', () {
      expect(extractBracketed('<<a>> <<b>>', open: '<<', close: '>>'), [
        'a',
        'b',
      ]);
    });

    test('keeps empty brackets as empty strings', () {
      expect(extractBracketed('[] [x]'), ['', 'x']);
    });

    test('gives an empty list when there are no brackets', () {
      expect(extractBracketed('no brackets here'), equals(<String>[]));
    });

    test('ends each token at the next close, without nesting', () {
      expect(extractBracketed('[a [b] c]'), ['a [b']);
    });

    test('ignores an open with no close after it', () {
      expect(extractBracketed('[a] [b'), ['a']);
    });

    test('spans lines', () {
      expect(extractBracketed('[a\nb]'), ['a\nb']);
    });

    test('rejects empty delimiters', () {
      expect(() => extractBracketed('[a]', open: ''), throwsArgumentError);
      expect(() => extractBracketed('[a]', close: ''), throwsArgumentError);
    });
  });

  group('splitCells', () {
    test('makes one cell per character with an empty separator', () {
      expect(splitCells(['12', '34'], '', int.parse), [
        [1, 2],
        [3, 4],
      ]);
    });

    test('splits on a separator', () {
      expect(splitCells(['a b', 'c d'], ' ', (s) => s), [
        ['a', 'b'],
        ['c', 'd'],
      ]);
    });
  });

  test('ParseUtil is exported', () {
    expect(ParseUtil.binaryToDecimal('1011'), 11);
  });
}
