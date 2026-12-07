import 'package:aoc/grid.dart';
import 'package:fs_graphs/fs_graphs.dart';
import 'package:test/test.dart';

Board<String> _board(String text) =>
    Board<String>(field: [for (final line in text.split('\n')) line.split('')]);

String _text(Board<String> board) => board.toString().trimRight();

void main() {
  group('BoardTransforms', () {
    // abc
    // def
    final board = _board('abc\ndef');

    test('transposed', () {
      expect(_text(board.transposed()), 'ad\nbe\ncf');
      expect(_text(board.transposed().transposed()), 'abc\ndef');
    });

    test('rotates both ways', () {
      expect(_text(board.rotatedClockwise()), 'da\neb\nfc');
      expect(_text(board.rotatedCounterClockwise()), 'cf\nbe\nad');
      expect(
        _text(board.rotatedClockwise().rotatedCounterClockwise()),
        'abc\ndef',
      );
    });

    test('four turns give the same board', () {
      var turned = board;
      for (var i = 0; i < 4; i++) {
        turned = turned.rotatedClockwise();
      }
      expect(_text(turned), 'abc\ndef');
    });

    test('flips', () {
      expect(_text(board.flippedLeftRight()), 'cba\nfed');
      expect(_text(board.flippedUpDown()), 'def\nabc');
    });

    test('leaves the original unchanged', () {
      board.rotatedClockwise()[const AbsoluteCoordinate(row: 0, col: 0)] = 'z';
      expect(_text(board), 'abc\ndef');
    });
  });

  group('RepeatingBoard', () {
    test('wrap handles negatives and large values', () {
      final board = _board('abc\ndef\nghi');
      expect(
        board.wrap(const AbsoluteCoordinate(row: -1, col: 4)),
        const AbsoluteCoordinate(row: 2, col: 1),
      );
      expect(
        board.wrap(const AbsoluteCoordinate(row: -3, col: -4)),
        const AbsoluteCoordinate(row: 0, col: 2),
      );
      expect(board.valueWrapped(const AbsoluteCoordinate(row: 7, col: 7)), 'e');
    });

    test('2023 day 21 example on the infinite garden', () {
      final garden = _board(
        [
          '...........',
          '.....###.#.',
          '.###.##..#.',
          '..#.#...#..',
          '....#.#....',
          '.##..S####.',
          '.##..#...#.',
          '.......##..',
          '.##.#.####.',
          '.##..##.##.',
          '...........',
        ].join('\n'),
      );
      final start = garden.positionsOf('S').single;
      final open = garden.repeatingEdges((_, to) => to != '#');

      int reachable(int steps) {
        final result = breadthFirstSearch([start], open, maxDistance: steps);
        return result.distances.values
            .where((distance) => distance.isEven == steps.isEven)
            .length;
      }

      expect(reachable(6), 16);
      expect(reachable(10), 50);
      expect(reachable(50), 1594);
      expect(reachable(100), 6536);
    });
  });

  group('SparseBoard', () {
    test('fromLines, lookup and positionsOf', () {
      final board = SparseBoard.fromLines(['#..', '..#', '.#.']);
      expect(board.length, 3);
      expect(board[const AbsoluteCoordinate(row: 1, col: 2)], '#');
      expect(board[const AbsoluteCoordinate(row: 0, col: 1)], isNull);
      expect(
        board.containsSquare(const OffsetCoordinate(row: 2, col: 1)),
        isTrue,
      );
      expect(board.positionsOf('#').toSet(), board.squares.toSet());
    });

    test('bounds and render grow with the board', () {
      final board = SparseBoard.fromLines(['#.', '.#']);
      expect(board.bounds, (minRow: 0, maxRow: 1, minCol: 0, maxCol: 1));
      expect(board.render(), '#.\n.#');

      board[const AbsoluteCoordinate(row: -1, col: 3)] = 'X';
      expect(board.bounds, (minRow: -1, maxRow: 1, minCol: 0, maxCol: 3));
      expect(board.render(empty: ' '), '   X\n#   \n #  ');
    });

    test('remove, copy and cells', () {
      final board = SparseBoard<int>();
      const square = AbsoluteCoordinate(row: 5, col: -5);
      board[square] = 7;
      final copy = board.copy();
      expect(board.remove(square), 7);
      expect(board.remove(square), isNull);
      expect(board.length, 0);
      expect(copy[square], 7);
      expect(() => copy.cells[square] = 1, throwsUnsupportedError);
      expect(() => board.bounds, throwsStateError);
      expect(board.render(), '');
    });
  });

  group('Regions', () {
    int price1(String text) =>
        _board(text).regions().fold(0, (sum, r) => sum + r.area * r.perimeter);
    int price2(String text) =>
        _board(text).regions().fold(0, (sum, r) => sum + r.area * r.sides);

    test('floodFill with a set lookup', () {
      final open = {
        for (var col = 0; col < 3; col++) AbsoluteCoordinate(row: 0, col: col),
        const AbsoluteCoordinate(row: 5, col: 5),
      };
      final filled = floodFill(
        [const AbsoluteCoordinate(row: 0, col: 0)],
        (s) => [
          AbsoluteCoordinate(row: s.row, col: s.col + 1),
          AbsoluteCoordinate(row: s.row, col: s.col - 1),
        ].where(open.contains),
      );
      expect(filled.length, 3);
    });

    test('single square and L shape', () {
      const a = AbsoluteCoordinate(row: 0, col: 0);
      const b = AbsoluteCoordinate(row: 1, col: 0);
      const c = AbsoluteCoordinate(row: 1, col: 1);
      expect(perimeterOf({a}), 4);
      expect(sidesOf({a}), 4);
      expect(perimeterOf({a, b, c}), 8);
      expect(sidesOf({a, b, c}), 6);
      // Two squares touching only at a corner.
      expect(sidesOf({a, c}), 8);
    });

    test('regions are in top-left-first order', () {
      final regions = _board('AAB\nCAB').regions();
      expect(regions.map((r) => r.value), ['A', 'B', 'C']);
      expect(regions.map((r) => r.area), [3, 2, 1]);
    });

    test('2024 day 12 small example', () {
      const text = 'AAAA\nBBCD\nBBCC\nEEEC';
      expect(_board(text).regions().length, 5);
      expect(price1(text), 140);
      expect(price2(text), 80);
    });

    test('2024 day 12 regions inside regions', () {
      const text = 'OOOOO\nOXOXO\nOOOOO\nOXOXO\nOOOOO';
      expect(price1(text), 772);
      expect(price2(text), 436);
    });

    test('2024 day 12 E shape', () {
      const text = 'EEEEE\nEXXXX\nEEEEE\nEXXXX\nEEEEE';
      final e = _board(text).regions().first;
      expect(e.area, 17);
      expect(e.sides, 12);
      expect(price2(text), 236);
    });

    test('2024 day 12 diagonal touching', () {
      const text = 'AAAAAA\nAAABBA\nAAABBA\nABBAAA\nABBAAA\nAAAAAA';
      expect(price2(text), 368);
    });

    test('2024 day 12 larger example', () {
      const text =
          'RRRRIICCFF\n'
          'RRRRIICCCF\n'
          'VVRRRCCFFF\n'
          'VVRCCCJFFF\n'
          'VVVVCJJCFE\n'
          'VVIVCCJJEE\n'
          'VVIIICJJEE\n'
          'MIIIIIJJEE\n'
          'MIIISIJEEE\n'
          'MMMISSJEEE';
      expect(price1(text), 1930);
      expect(price2(text), 1206);
    });
  });
}
