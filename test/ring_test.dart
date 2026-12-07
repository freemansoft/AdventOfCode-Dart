import 'package:aoc/collections.dart';
import 'package:test/test.dart';

/// 2017 day 1: the sum of the digits that match the digit [offset] places
/// further round the circular list.
int _captcha(String digits, int offset) {
  final ring = Ring(digits.split('').map(int.parse));
  var sum = 0;
  for (var i = 0; i < ring.length; i++) {
    if (ring[i] == ring[i + offset]) sum += ring[i];
  }
  return sum;
}

void main() {
  group('Ring', () {
    final ring = Ring('abcdef'.split(''));

    test('positions wrap both ways', () {
      expect(ring.length, 6);
      expect(ring[0], 'a');
      expect(ring[7], 'b');
      expect(ring[-1], 'f');
      expect(ring[-7], 'f');
      expect(ring.wrap(13), 1);
      expect(ring.wrap(-2), 4);
    });

    test('forward and backward steps', () {
      expect(ring.forward(1, 3), 2);
      expect(ring.forward(3, 1), 4);
      expect(ring.backward(3, 1), 2);
      expect(ring.backward(1, 3), 4);
      expect(ring.forward(2, 2), 0);
      expect(ring.backward(2, 2), 0);
      // Positions off the ring are wrapped first.
      expect(ring.forward(-1, 7), 2);
    });

    test('forward and backward between different positions make a lap', () {
      for (var a = 0; a < ring.length; a++) {
        for (var b = 0; b < ring.length; b++) {
          if (a == b) continue;
          expect(ring.forward(a, b) + ring.backward(a, b), ring.length);
        }
      }
    });

    test('shortest picks the nearer direction', () {
      expect(ring.shortest(0, 1), 1);
      expect(ring.shortest(0, 5), 1);
      expect(ring.shortest(0, 3), 3);
      expect(ring.shortest(4, 4), 0);
    });

    test('indexOf finds an item or gives -1', () {
      expect(ring.indexOf('d'), 3);
      expect(ring.indexOf('z'), -1);
    });

    test('stepsTo counts forward to the next match', () {
      expect(ring.stepsTo('c', from: 0), 2);
      expect(ring.stepsTo('a', from: 4), 2);
      expect(ring.stepsTo('a', from: -2), 2);
    });

    test('stepsTo its own item is a full lap unless includeStart', () {
      expect(ring.stepsTo('c', from: 2), 6);
      expect(ring.stepsTo('c', from: 2, includeStart: true), 0);
      expect(ring.stepsTo('d', from: 2, includeStart: true), 1);
    });

    test('stepsTo finds the nearest of repeated items', () {
      final repeats = Ring('abab'.split(''));
      expect(repeats.stepsTo('a', from: 0), 2);
      expect(repeats.stepsTo('b', from: 0), 1);
      expect(repeats.stepsTo('b', from: 1), 2);
      expect(repeats.stepsTo('a', from: 1, includeStart: true), 1);
    });

    test('stepsTo is null for an item not on the ring', () {
      expect(ring.stepsTo('z', from: 0), isNull);
      expect(ring.stepsTo('z', from: 0, includeStart: true), isNull);
    });

    test('a ring of one', () {
      final single = Ring(['x']);
      expect(single[5], 'x');
      expect(single.forward(0, 3), 0);
      expect(single.stepsTo('x', from: 0), 1);
      expect(single.stepsTo('x', from: 0, includeStart: true), 0);
    });

    test('rotated starts at the given position', () {
      expect(Ring([1, 2, 3, 4]).rotated(1), [2, 3, 4, 1]);
      expect(Ring([1, 2, 3, 4]).rotated(-1), [4, 1, 2, 3]);
      expect(Ring([1, 2, 3, 4]).rotated(4), [1, 2, 3, 4]);
    });

    test('items cannot be changed', () {
      expect(() => ring.items[0] = 'z', throwsUnsupportedError);
    });

    test('rejects empty items', () {
      expect(() => Ring(<int>[]), throwsArgumentError);
    });

    test('2017 day 1 examples, next digit', () {
      expect(_captcha('1122', 1), 3);
      expect(_captcha('1111', 1), 4);
      expect(_captcha('1234', 1), 0);
      expect(_captcha('91212129', 1), 9);
    });

    test('2017 day 1 examples, halfway around', () {
      for (final (digits, sum) in [
        ('1212', 6),
        ('1221', 0),
        ('123425', 4),
        ('123123', 12),
        ('12131415', 4),
      ]) {
        expect(_captcha(digits, digits.length ~/ 2), sum, reason: digits);
      }
    });
  });
}
