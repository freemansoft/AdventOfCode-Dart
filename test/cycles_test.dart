import 'package:aoc/iterables.dart';
import 'package:test/test.dart';

/// A step with a tail before the loop: 0 -> 1 -> ... -> 4, then
/// 4 -> 5 -> 6 -> 7 -> 8 -> 4 forever.
int _step(int n) => n < 8 ? n + 1 : 4;

void main() {
  group('findCycle', () {
    test('finds a cycle with a tail', () {
      expect(findCycle([5, 1, 2, 3, 1, 2, 3]), (start: 1, length: 3));
      expect(findCycle(iterate(0, _step)), (start: 4, length: 5));
    });

    test('finds a cycle with no tail', () {
      expect(findCycle(['a', 'b', 'a']), (start: 0, length: 2));
    });

    test('finds a state that repeats straight away', () {
      expect(findCycle(iterate(3, (n) => n)), (start: 0, length: 1));
    });

    test('returns null when nothing repeats', () {
      expect(findCycle([1, 2, 3]), isNull);
      expect(findCycle(<int>[]), isNull);
    });

    test('compares states by key', () {
      final states = iterate(<int>[0], (list) => [(list.first + 1) % 3]);
      // Lists are only equal to themselves, so without a key there is no
      // repeat.
      expect(findCycle(states.take(10)), isNull);
      expect(findCycle(states, key: (list) => list.first), (
        start: 0,
        length: 3,
      ));
    });
  });

  group('stateAfter', () {
    int bruteForce(int steps) => iterate(0, _step).elementAt(steps);

    test('matches brute force for small step counts', () {
      for (var steps = 0; steps < 40; steps++) {
        expect(
          stateAfter(0, _step, steps),
          bruteForce(steps),
          reason: '$steps',
        );
      }
    });

    test('returns the seed after 0 steps', () {
      expect(stateAfter(0, _step, 0), 0);
    });

    test('jumps ahead a billion steps', () {
      // After the tail of 4, the loop 4..8 repeats every 5 steps.
      expect(stateAfter(0, _step, 1000000000), 4 + (1000000000 - 4) % 5);
      expect(stateAfter(0, _step, 1000000002), bruteForce(12));
    });

    test('compares states by key', () {
      List<int> rotate(List<int> list) => [...list.skip(1), list.first];
      final after = stateAfter(
        [1, 2, 3, 4],
        rotate,
        1000000001,
        key: (list) => list.join(','),
      );
      expect(after, [2, 3, 4, 1]);
    });

    test('rejects negative steps', () {
      expect(() => stateAfter(0, _step, -1), throwsArgumentError);
    });
  });
}
