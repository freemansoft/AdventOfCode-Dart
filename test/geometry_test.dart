import 'package:aoc/geometry.dart';
import 'package:aoc/grid.dart';
import 'package:test/test.dart';

const _digPlan = '''
R 6 (#70c710)
D 5 (#0dc571)
L 2 (#5713f0)
D 2 (#d2c081)
R 2 (#59c680)
D 2 (#411b91)
L 5 (#8ceee2)
U 2 (#caa173)
L 1 (#1b58a2)
U 2 (#caa171)
R 2 (#7807d2)
U 3 (#a77fa3)
L 2 (#015232)
U 2 (#7a21e3)''';

const _steps = {'U': (-1, 0), 'D': (1, 0), 'L': (0, -1), 'R': (0, 1)};

List<AbsoluteCoordinate> _corners(Iterable<(String, int)> moves) {
  var row = 0;
  var col = 0;
  final corners = <AbsoluteCoordinate>[];
  for (final (direction, length) in moves) {
    final (dr, dc) = _steps[direction]!;
    row += dr * length;
    col += dc * length;
    corners.add(AbsoluteCoordinate(row: row, col: col));
  }
  return corners;
}

int _lagoon(List<AbsoluteCoordinate> corners) =>
    interiorPoints(corners) + boundaryPoints(corners);

List<AbsoluteCoordinate> _square(List<(int, int)> points) => [
  for (final (row, col) in points) AbsoluteCoordinate(row: row, col: col),
];

void main() {
  group('polygon', () {
    final rectangle = _square([(0, 0), (0, 3), (2, 3), (2, 0)]);

    test('measures a rectangle', () {
      expect(twiceArea(rectangle), 12);
      expect(polygonArea(rectangle), 6.0);
      expect(boundaryPoints(rectangle), 10);
      expect(interiorPoints(rectangle), 2);
    });

    test('gives the same area either way round', () {
      expect(twiceArea(rectangle.reversed), 12);
    });

    test('measures an L shape', () {
      // ###
      // #.#
      // #.###
      // #...#
      // #####
      final shape = _square([(0, 0), (0, 2), (2, 2), (2, 4), (4, 4), (4, 0)]);
      expect(polygonArea(shape), 12.0);
      expect(boundaryPoints(shape), 16);
      expect(interiorPoints(shape), 5);
    });

    test('counts lattice points on diagonal edges', () {
      final triangle = _square([(0, 0), (4, 0), (0, 4)]);
      expect(boundaryPoints(triangle), 12);
      expect(twiceArea(triangle), 16);
      expect(interiorPoints(triangle), 3);
    });

    test('gives zero for too few corners', () {
      expect(twiceArea(_square([(0, 0), (5, 5)])), 0);
      expect(interiorPoints(_square([(0, 0), (5, 5)])), 0);
    });

    test('2023 day 18 part 1 lagoon is 62', () {
      final moves = [
        for (final line in _digPlan.split('\n'))
          (line.split(' ')[0], int.parse(line.split(' ')[1])),
      ];
      expect(_lagoon(_corners(moves)), 62);
    });

    test('2023 day 18 part 2 lagoon is 952408144115', () {
      final moves = [
        for (final line in _digPlan.split('\n'))
          (
            'RDLU'[int.parse(line[line.length - 2])],
            int.parse(
              line.substring(line.length - 7, line.length - 2),
              radix: 16,
            ),
          ),
      ];
      expect(_lagoon(_corners(moves)), 952408144115);
    });
  });

  group('Point3', () {
    test('parses and prints', () {
      expect(Point3.parse('1, 2,-3'), const Point3(1, 2, -3));
      expect(const Point3(1, 2, -3).toString(), '1,2,-3');
      expect(() => Point3.parse('1,2'), throwsFormatException);
    });

    test('does arithmetic', () {
      const a = Point3(1, 2, 3);
      expect(a + const Point3(1, 1, 1), const Point3(2, 3, 4));
      expect(a - const Point3(1, 1, 1), const Point3(0, 1, 2));
      expect(a * -2, const Point3(-2, -4, -6));
      expect(a.manhattanDistanceTo(const Point3(-1, 2, 7)), 6);
    });

    test('has 6 face neighbours', () {
      final n = Point3.origin.neighbours.toSet();
      expect(n, hasLength(6));
      expect(n.every((p) => p.manhattanDistanceTo(Point3.origin) == 1), true);
    });

    test('works in sets', () {
      expect({const Point3(1, 2, 3), Point3.parse('1,2,3')}, hasLength(1));
    });

    test('2022 day 18 small example has 10 exposed faces', () {
      final cubes = {Point3.parse('1,1,1'), Point3.parse('2,1,1')};
      final faces = cubes
          .expand((c) => c.neighbours)
          .where((n) => !cubes.contains(n))
          .length;
      expect(faces, 10);
    });
  });

  group('Box3', () {
    test('parses the 2023 day 22 format', () {
      final brick = Box3.parse('1,0,1~1,2,1');
      expect(brick.min, const Point3(1, 0, 1));
      expect(brick.max, const Point3(1, 2, 1));
      expect(brick.volume, 3);
      expect(brick.points, [
        const Point3(1, 0, 1),
        const Point3(1, 1, 1),
        const Point3(1, 2, 1),
      ]);
      expect(brick.toString(), '1,0,1~1,2,1');
      expect(() => Box3.parse('1,0,1'), throwsFormatException);
    });

    test('normalises corners', () {
      final box = Box3(const Point3(3, 0, 5), const Point3(1, 2, 4));
      expect(box.min, const Point3(1, 0, 4));
      expect(box.max, const Point3(3, 2, 5));
      expect(box, Box3.parse('1,0,4~3,2,5'));
      expect(box.hashCode, Box3.parse('1,0,4~3,2,5').hashCode);
      expect(box.volume, 18);
    });

    test('contains, overlaps and intersects', () {
      final a = Box3.parse('0,0,0~2,2,2');
      final b = Box3.parse('2,1,0~4,4,0');
      final c = Box3.parse('3,3,3~4,4,4');
      expect(a.contains(const Point3(2, 2, 2)), true);
      expect(a.contains(const Point3(3, 2, 2)), false);
      expect(a.overlaps(b), true);
      expect(a.intersection(b), Box3.parse('2,1,0~2,2,0'));
      expect(a.overlaps(c), false);
      expect(a.intersection(c), isNull);
    });

    test('shifts', () {
      final brick = Box3.parse('0,0,2~2,0,2');
      expect(brick.shift(const Point3(0, 0, -1)), Box3.parse('0,0,1~2,0,1'));
    });
  });

  group('Fraction', () {
    test('normalises sign and reduces', () {
      expect(Fraction.fromInt(2, -4), Fraction.fromInt(-1, 2));
      expect(Fraction.fromInt(2, -4).denominator, BigInt.two);
      expect(Fraction.fromInt(6, 3).toString(), '2');
      expect(Fraction.fromInt(-6, 8).toString(), '-3/4');
      expect(Fraction.fromInt(0, -5), Fraction.zero);
    });

    test('does arithmetic', () {
      final half = Fraction.fromInt(1, 2);
      final third = Fraction.fromInt(1, 3);
      expect(half + third, Fraction.fromInt(5, 6));
      expect(half - third, Fraction.fromInt(1, 6));
      expect(half * third, Fraction.fromInt(1, 6));
      expect(half / third, Fraction.fromInt(3, 2));
      expect(-half, Fraction.fromInt(-1, 2));
      expect(third + third + third, Fraction.one);
    });

    test('rejects division by zero', () {
      expect(() => Fraction.fromInt(1, 0), throwsArgumentError);
      expect(() => Fraction.one / Fraction.zero, throwsArgumentError);
    });

    test('converts', () {
      expect(Fraction.fromInt(10, 2).isInteger, true);
      expect(Fraction.fromInt(10, 2).toInt(), 5);
      expect(Fraction.fromInt(7, 2).isInteger, false);
      expect(() => Fraction.fromInt(7, 2).toInt(), throwsStateError);
      expect(() => Fraction.fromInt(7, 2).toBigInt(), throwsStateError);
      expect(Fraction.fromInt(7, 2).toDouble(), 3.5);
    });

    test('compares', () {
      final values = [
        Fraction.fromInt(1, 2),
        Fraction.fromInt(-3),
        Fraction.fromInt(1, 3),
      ]..sort();
      expect(values.map((f) => f.toString()), ['-3', '1/3', '1/2']);
      expect(Fraction.fromInt(1, 3) < Fraction.fromInt(1, 2), true);
      expect(Fraction.fromInt(2, 4) >= Fraction.fromInt(1, 2), true);
    });

    test('stays exact beyond int range', () {
      final big = Fraction(BigInt.parse('1${'0' * 30}'));
      final product = big * big / Fraction(BigInt.parse('1${'0' * 59}'));
      expect(product, Fraction.fromInt(10));
      expect(product.toInt(), 10);
      expect(big.toInt, throwsStateError);
      expect(big.toBigInt(), BigInt.parse('1${'0' * 30}'));
      final huge = Fraction(
        BigInt.two.pow(2000),
        BigInt.two.pow(1999) * BigInt.from(3),
      );
      expect(huge.toDouble(), closeTo(2 / 3, 1e-12));
    });
  });

  group('solveLinearSystem', () {
    test('solves the 2024 day 13 claw machine example', () {
      final answer = solveLinearInts([
        [94, 22, 8400],
        [34, 67, 5400],
      ])!;
      expect(answer.map((f) => f.toInt()), [80, 40]);
    });

    test('gives fractions when the answer is not whole', () {
      final answer = solveLinearInts([
        [2, 0, 3],
        [0, 4, 1],
      ]);
      expect(answer, [Fraction.fromInt(3, 2), Fraction.fromInt(1, 4)]);
      expect(answer!.every((f) => f.isInteger), false);
    });

    test('swaps rows when a pivot is zero', () {
      final answer = solveLinearInts([
        [0, 1, 1, 5],
        [1, 0, 1, 4],
        [1, 1, 0, 3],
      ]);
      expect(answer, [Fraction.one, Fraction.fromInt(2), Fraction.fromInt(3)]);
    });

    test('returns null for a singular system', () {
      expect(
        solveLinearInts([
          [1, 2, 3],
          [2, 4, 6],
        ]),
        isNull,
      );
      expect(
        solveLinearInts([
          [1, 2, 3],
          [2, 4, 7],
        ]),
        isNull,
      );
    });

    test('leaves the caller lists alone', () {
      final rows = [
        [Fraction.fromInt(2), Fraction.fromInt(4)],
      ];
      expect(solveLinearSystem(rows), [Fraction.fromInt(2)]);
      expect(rows.single, [Fraction.fromInt(2), Fraction.fromInt(4)]);
    });

    test('rejects rows of the wrong length', () {
      expect(
        () => solveLinearInts([
          [1, 2],
          [3, 4],
        ]),
        throwsArgumentError,
      );
    });
  });

  group('intersectPaths', () {
    test('finds where the 2023 day 24 example hailstones cross', () {
      final hit = intersectPaths((19, 13), (-2, 1), (18, 19), (-1, -1))!;
      expect(hit.x, Fraction.fromInt(43, 3));
      expect(hit.y, Fraction.fromInt(46, 3));
      expect(hit.x.toDouble(), closeTo(14.333, 0.001));
      expect(hit.t1, Fraction.fromInt(7, 3));
      expect(hit.t2, Fraction.fromInt(11, 3));
      expect(hit.t1 >= Fraction.zero && hit.t2 >= Fraction.zero, true);
    });

    test('reports a crossing in the past with a negative time', () {
      // 19, 13 @ -2, 1 and 20, 19 @ 1, -5 crossed in the past for the
      // first hailstone.
      final hit = intersectPaths((19, 13), (-2, 1), (20, 19), (1, -5))!;
      expect(hit.t1, Fraction.fromInt(-11, 9));
      expect(hit.t2, Fraction.fromInt(13, 9));
    });

    test('returns null for parallel paths', () {
      expect(intersectPaths((18, 19), (-1, -1), (20, 25), (-2, -2)), isNull);
      expect(intersectPaths((0, 0), (1, 0), (5, 0), (2, 0)), isNull);
    });

    test('stays exact with real input sized numbers', () {
      final hit = intersectPaths(
        (200000000000000, 300000000000000),
        (100, -200),
        (300000000000000, 200000000000000),
        (-150, 250),
      )!;
      expect(
        hit.x,
        Fraction.fromInt(200000000000000) + hit.t1 * Fraction.fromInt(100),
      );
      expect(
        hit.x,
        Fraction.fromInt(300000000000000) + hit.t2 * Fraction.fromInt(-150),
      );
    });
  });
}
