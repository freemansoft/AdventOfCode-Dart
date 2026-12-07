import 'package:aoc/grid.dart';
import 'package:test/test.dart';

void main() {
  group('Direction', () {
    test('turns clockwise and counter-clockwise', () {
      expect(Direction.up.turnRight, Direction.right);
      expect(Direction.left.turnRight, Direction.up);
      expect(Direction.up.turnLeft, Direction.left);
      expect(Direction.right.reverse, Direction.left);
      for (final direction in Direction.values) {
        expect(direction.turnRight.turnLeft, direction);
        expect(direction.reverse.reverse, direction);
      }
    });

    test('moves a square', () {
      const square = AbsoluteCoordinate(row: 5, col: 5);
      expect(
        Direction.up.moveFrom(square),
        const AbsoluteCoordinate(row: 4, col: 5),
      );
      expect(
        Direction.left.moveFrom(square, 3),
        const AbsoluteCoordinate(row: 5, col: 2),
      );
      expect(Direction.down.offset, const OffsetCoordinate(row: 1, col: 0));
    });

    test('reads puzzle symbols', () {
      expect('^>v<'.split('').map(Direction.fromSymbol), [
        Direction.up,
        Direction.right,
        Direction.down,
        Direction.left,
      ]);
      expect(Direction.fromSymbol('r'), Direction.right);
      expect(Direction.fromSymbol('N'), Direction.up);
      expect(() => Direction.fromSymbol('x'), throwsArgumentError);
    });

    test('knows horizontal from vertical', () {
      expect(Direction.left.isHorizontal, isTrue);
      expect(Direction.up.isVertical, isTrue);
      expect(Direction.up.isHorizontal, isFalse);
    });
  });
}
