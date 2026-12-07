import 'package:aoc/aoc.dart';
import 'package:test/test.dart';

void main() {
  test('aoc.dart exports minimum cut from fs_graphs', () {
    // Two triangles joined by one wire.
    const wires = {
      'a': ['b', 'c', 'd'],
      'b': ['a', 'c'],
      'c': ['a', 'b'],
      'd': ['a', 'e', 'f'],
      'e': ['d', 'f'],
      'f': ['d', 'e'],
    };
    final cut = minimumCutUnweighted(wires.keys, (node) => wires[node]!)!;
    expect(cut.weight, 1);
    expect(cut.side, anyOf({'a', 'b', 'c'}, {'d', 'e', 'f'}));
  });
}
