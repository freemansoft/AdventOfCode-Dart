# Tools available for Advent of Code solutions

Everything you can use when solving a puzzle, grouped by the kind of problem it helps with. The helpers live in `lib/src/` and each solution and test gets most of it from one import:

```dart
import 'package:aoc/aoc.dart';
```

That brings in this repo's helpers, `GenericDay`, [`package:collection`](https://pub.dev/packages/collection), the graph searches in [`fs_graphs`](#graphs-and-shortest-paths) and a few sequences such as `range` and `cycle`. The few extra algorithms in [`package:graphs`](#from-packagegraphs) need one more step.

Sections:

- [Daily workflow](#daily-workflow)
- [Reading the input](#reading-the-input)
- [Grids and boards](#grids-and-boards)
- [Graphs and shortest paths](#graphs-and-shortest-paths)
- [Lists, maps and strings](#lists-maps-and-strings)
- [Math and sequences](#math-and-sequences)
- [Counting and combinations](#counting-and-combinations)
- [Ranges of numbers](#ranges-of-numbers)
- [Geometry](#geometry)
- [Gotchas](#gotchas)

## Daily workflow

| Tool | What it does |
| --- | --- |
| `dart run day_generator.dart <day>` | Creates `solutions/dayDD.dart` and `test/dayDD_test.dart`, adds the day to `solutions/index.dart` and to the `days` list in `main.dart`, and downloads your input to `input/aocDD.txt`, and creates `input/aocDD_examples.txt` for the puzzle's examples. Never overwrites a day you started; `--force-input` downloads the input again. Uses the latest event's year (this year from December, otherwise last year); add `--year 2024` for an older one. |
| `getSessionToken()` | Asks for your adventofcode.com `session` cookie once and saves it in `.dart_tool/aoc/.session_token`. Delete that file when it expires. |
| `GenericDay<T>` | Base class for each day. `T` is what `parseInput()` returns, such as `GenericDay<List<int>>` with `input.getInts()` or `GenericDay<Board<String>>` with `input.getBoard()`, so the solve methods get a typed value. Fill in `solvePart1()` and `solvePart2()`; `parseInput()` is optional. Answers are usually `int`; declare `String solvePart2()` for text answers like `co,de,ka,ta`. |
| `GenericDay.input` | The day's `InputUtil`. |
| `input/aocDD_examples.txt` | Every example from the puzzle, each under a `>>> part 1: <answer>` line, pasted in by you. Any number per part. Each becomes its own test, and `dart run main.dart --sample` checks each with ✓ or ✗. A marker without an answer is skipped. |
| `PuzzleExample` | One example from that file: `part`, `number`, `text`, `answer` (or `null`), `name` such as `Part 1 example 2`, and `isAnswer(result)`, which compares as text. `PuzzleExample.read(day)` and `PuzzleExample.parse(text)` give the list. |
| `GenericDay.examples` | The day's examples from its examples file, or an empty list without one. |
| `GenericDay.useExample(example)` | Switches a day's input to one example. Then `solvePart(example.part)` gives its answer. |
| `GenericDay.solvePart(part)` | Calls `solvePart1()` or `solvePart2()` for part 1 or 2. |
| `input/aocDD_sample.txt` | Older days' single example per part (`aocDD_sample2.txt` for part 2). Still read by `--sample` when a day has no examples file. |
| `GenericDay.useSampleInput(part:)` | Switches an older day to its sample file. |
| `GenericDay.inputForTesting = '...'` | Replaces the input with any text, for tests. |
| `GenericDay.printSolutions()` | Solves both parts and prints each answer with how long it took. |
| `dart run main.dart` | Runs the last day listed in `main.dart` on your real input. `-a` runs all of them; `-s` or `--sample` runs every example instead, with ✓ or ✗ against its answer. |
| `test/dayDD_test.dart` | Runs one test per example in the examples file; add your real answers once solved to catch regressions. |

## Reading the input

`InputUtil`, available as `input` inside a day. `GenericDay` and `InputUtil` are also available on their own with `import 'package:aoc/runner.dart';`.

| Tool | Returns |
| --- | --- |
| `asString` | The whole input as one string. |
| `getPerLine()` | One string per line. |
| `getParagraphLines()` | Groups of lines separated by blank lines, such as rules then updates. |
| `getBy(pattern)` | The input split on `pattern`, such as `','`. |
| `getInts()` | Every whole number in the input. See `extractInts` below. |
| `getIntsPerLine()` | Every whole number on each line, one list per line, such as `p=0,4 v=3,-3`. |
| `getMatches(RegExp(...))` | The regex match for each line; read pieces with `match[1]` or `match.namedGroup('name')`. Names the first line that doesn't match. |
| `getBoard()` | The input as a `Board<String>`, one square per character, for maps and mazes. |
| `getDigitBoard()` | The input as a `Board<int>` of single digits, for height maps. `unparsableValue:` replaces non-digits. |
| `perLineToCells(lines, splitChars, convert)` | A grid: each line split on `splitChars` (`''` for one cell per character) and converted. Pass the result to `Board(field: ...)`. |
| `getPerWhitespace()` | Every word or number, splitting on any run of spaces, tabs or newlines. |
| `InputUtil.sample(day, part:)` | An older day's example from `input/aocDD_sample.txt`, or `aocDD_sample2.txt` for part 2 when it exists. Says which file to fill in when it's missing or empty. New days use `input/aocDD_examples.txt`; see `PuzzleExample`. |
| `InputUtil.fromMultiLineString(text)` | An `InputUtil` built from a string, for tests. Its lines are split the same way as the input file. |

The same parsing works on any string or list of lines, such as one line or one paragraph, as plain functions. These and `ParseUtil` are also available on their own with `import 'package:aoc/parsing.dart';`.

| Tool | Returns |
| --- | --- |
| `splitLines(text)` | One string per line. Accepts `\r\n`; a final newline doesn't add an empty line. |
| `splitParagraphs(lines)` | Groups of lines separated by blank lines. |
| `splitWords(text)` | Every word, splitting on any run of whitespace. |
| `extractIntsPerLine(lines)` | `extractInts` on each line, keeping each line's numbers together. |
| `matchEachLine(lines, pattern)` | The regex match for each line; throws a `FormatException` naming the first line that doesn't match. |
| `extractInts(text)` | Every whole number, ignoring the text around them: `extractInts('p=0,4 v=3,-3')` is `[0, 4, 3, -3]`. Pass `negatives: false` when `-` is a separator, as in `3-7`. |
| `extractBracketed(text)` | The text inside each pair of brackets: `extractBracketed('[3] [1-9]')` is `['3', '1-9']`. Pass `open:` and `close:` for other brackets, such as `(` and `)`. Brackets don't nest. |
| `splitCells(lines, separator, convert)` | A grid: each line split on `separator` (`''` for one cell per character) and converted. Pass the result to `Board(field: ...)`. |

`ParseUtil`:

| Tool | Returns |
| --- | --- |
| `ParseUtil.stringListToIntList(strings)` | `int.parse` on every string. |
| `ParseUtil.binaryToDecimal('1011')` | `11`. |

## Grids and boards

All of these are also available on their own with `import 'package:aoc/grid.dart';`.

### `Board<T>`

A rectangular grid stored as `board[row][col]`, with row 0 at the top. The size is fixed; values can change.

| Tool | What it does |
| --- | --- |
| `Board(field: rows)` | Builds a board from a list of rows, copying them. |
| `Board.filled(width:, height:, fill:)` | A board with every square set to `fill`. |
| `boardFromLines(lines)` / `digitBoardFromLines(lines)` | A `Board<String>` of characters or a `Board<int>` of digits from lines of input. Rows must all be the same length. |
| `IntegerBoard.fromString('123\n456')` | A `Board<int>` from lines of digits. `unparsableValue:` replaces non-digits. |
| `board[square]` / `board[square] = value` | Read or change a square. |
| `getValueAt(row:, col:)` / `getValueAtPosition(position:)` | Read a square. |
| `setValueAt(...)` / `setValueAtPosition(...)` | Change a square. |
| `increment(row:, col:)` | Adds 1 to an `int` square. |
| `getRow(row)` / `getColumn(col)` | One row or column. |
| `isOnboard(position:)` / `containsPosition(position)` | Whether a square is on the board. |
| `adjacent(square)` | The up to 4 squares above, below, left and right. |
| `neighbours(square)` | The up to 8 squares around, including diagonals. |
| `adjacentWhere(square, value)` / `neighboursWhere(square, value)` | The same, but only squares holding `value`. |
| `edges(canMove, diagonals:)` | An `edges` function for `breadthFirstSearch`. `canMove(from, to)` gets the two squares' values: `board.edges((_, to) => to != '#')` for walls, `(from, to) => to - from <= 1` for climbing. |
| `weightedEdges(cost, diagonals:)` | The same for `dijkstra` and `aStar`. `cost(from, to)` returns the cost of the move, or `null` when it isn't allowed: `heat.weightedEdges((_, to) => to)`. |
| `positionsOf(value)` | Every square holding `value`. |
| `positionsOfAll(ignoreValue:)` | Every value mapped to the squares holding it, such as antennas grouped by frequency. |
| `count(value)` | How many squares hold `value`. |
| `minValue` / `maxValue` | Smallest and largest value. |
| `forEach(callback)` / `forPositions(squares, callback)` | Run code for every square, or for a list of squares. |
| `copy()` | An independent copy. |
| `toString()` | The grid as text, one line per row. |

### Positions and movement

| Tool | What it is |
| --- | --- |
| `Direction` | `up`, `right`, `down`, `left`. `turnRight`, `turnLeft` and `reverse` turn it; `moveFrom(square, n)` steps from a square; `offset` gives the step as an `OffsetCoordinate`. `Direction.fromSymbol` reads `^>v<`, `URDL` or `NESW`. |
| `AbsoluteCoordinate(row:, col:)` | A square on a board. `offsetTo(other)` gives the step to another square. `compareTo` sorts top to bottom, then left to right. |
| `OffsetCoordinate(row:, col:)` | A step or direction, such as `(-1, 0)` for up. `invert` reverses it; `absoluteFrom(square)` applies it. |
| `OffsetOutboundTransition(from: square, to: direction)` | Something standing on a square facing a direction, like a guard. `moveBy(n, wrapWidth:, wrapHeight:)` walks it forward, optionally wrapping around the edges. |
| `OffsetInboundTransition(from: direction, to: square)` | Arriving at a square from a direction. |
| `Transition(from:, to:)` | A directed move between any two coordinates. |
| `CoordinatePair(from:, to:)` | Two squares where order does not matter: `(a, b)` equals `(b, a)` and they count once in a `Set` or `Map`. `from` and `to` keep the order given, so `offset()` is the step from `from` to `to`. |
| `SquareTransitionDefs` / `EntryExitsTransitionDef` | Rules for how a square redirects movement, such as a mirror turning a beam: for each way in, the ways out. |
| `StepCoordinate(step:, location:)` | A position plus a step number, for recording when a square was reached. |

### Transforming boards

Each returns a new board and leaves the original unchanged. They work on boards of any shape: turning a 2 by 3 board gives a 3 by 2 board.

| Tool | What it does |
| --- | --- |
| `board.transposed()` | Swaps rows and columns, so columns can be searched as rows. Handy for mirror lines. |
| `board.rotatedClockwise()` | Turns a quarter turn clockwise; the left column becomes the top row. |
| `board.rotatedCounterClockwise()` | Turns a quarter turn counter-clockwise; the right column becomes the top row. |
| `board.flippedLeftRight()` | Reverses every row. |
| `board.flippedUpDown()` | Reverses the order of the rows. |

To tilt in all four directions, write "tilt up" once and turn the board between tilts.

### Repeating boards

For maps that "repeat infinitely in every direction". Squares can be anywhere, including negative rows and columns.

| Tool | What it does |
| --- | --- |
| `board.wrap(square)` | The square on the board that `square` lands on: `(-1, 4)` on a 3 by 3 board is `(2, 1)`. |
| `board.valueWrapped(square)` | The value at `square` on the repeating board. |
| `board.repeatingEdges(canMove)` | Like `board.edges`, but moves go off the edge into the next copy and squares keep their real position. Always pass `maxDistance` or `isGoal` to the search. |

```dart
final open = garden.repeatingEdges((_, to) => to != '#');
final result = breadthFirstSearch([start], open, maxDistance: 64);
// Squares reachable in exactly 64 steps.
final count = result.distances.values.where((d) => d.isEven).length;
```

### `SparseBoard<T>`

Stores only the interesting squares in a map, for grids that are huge and mostly empty or that grow in any direction (galaxies, spreading elves). Empty squares read as `null`.

| Tool | What it does |
| --- | --- |
| `SparseBoard<T>()` | An empty board. |
| `SparseBoard.fromLines(lines, empty: '.')` | A `SparseBoard<String>` holding every character except `empty`. |
| `sparse[square]` / `sparse[square] = value` | Read (`null` when empty) or set a square. |
| `remove(square)` | Empties a square and returns what it held. |
| `containsSquare(square)` | Whether the square holds a value. |
| `squares` / `cells` / `length` | The stored squares, a read-only map of squares to values, and how many there are. |
| `positionsOf(value)` | Every square holding `value`. |
| `bounds` | `(minRow:, maxRow:, minCol:, maxCol:)` of the stored squares, inclusive. Throws `StateError` when empty. |
| `render(empty: '.')` | The squares inside `bounds` as lines of text, for printing or comparing with the puzzle's pictures. |
| `copy()` | An independent copy. |

### Regions

| Tool | What it does |
| --- | --- |
| `floodFill(starts, neighbours)` | Every square reachable from `starts`. `neighbours` can be `board.edges(...)` or any function, such as a set lookup. |
| `board.regions()` | Every connected group of equal values (up, down, left, right), as a `Region`, top-left first. The same value can form several regions. |
| `Region<T>` | `value`, `squares`, and `area`, `perimeter`, `sides`. |
| `perimeterOf(squares)` | Fence length around a set of squares, including around holes. |
| `sidesOf(squares)` | Number of straight sides, including the sides of holes. Equals the number of corners. |

```dart
// 2024 day 12
final part1 = board.regions().map((r) => r.area * r.perimeter).sum;
final part2 = board.regions().map((r) => r.area * r.sides).sum;
```

## Graphs and shortest paths

### Searches in `fs_graphs`

From [fs-dart-tools](https://github.com/freemansoft/fs-dart-tools/tree/main/packages/graphs), included through `package:aoc/aoc.dart`. It is a git dependency in `pubspec.yaml`, pinned to a commit; change the `ref` there to pick up newer versions.

None of these need a graph object. Each takes an `edges` function that returns a node's neighbors, so a grid, a `(position, facing)` state, or a `Map` of connections can all be searched directly. Weighted searches take `(neighbor, cost)` records. For a plain grid, `board.edges(...)` and `board.weightedEdges(...)` build the function for you:

```dart
final result = breadthFirstSearch(
  [start],
  board.edges((_, to) => to != '#'),
  isGoal: (square) => square == end,
);
print(result.goalDistance);
```

| Tool | Use it for |
| --- | --- |
| `breadthFirstSearch(starts, edges, isGoal:, maxDistance:)` | Fewest steps when every move costs the same: mazes, flood fills, "reachable in 64 steps". |
| `dijkstra(starts, edges, isGoal:, maxDistance:)` | Lowest total cost when moves cost different amounts, such as turning costing 1000. |
| `aStar(starts, edges, heuristic:, isGoal:)` | Like `dijkstra` but faster, given an estimate of the remaining cost, such as Manhattan distance. |
| `longestSimplePath(start, edges, isGoal:)` | The most expensive route that never revisits a node. Brute force; shrink the graph with `contractGraph` first. |
| `contractGraph(keep, edges)` | Collapses corridors into single weighted edges between junctions. |
| `maximalCliques(nodes, neighbors)` | Every group where all members connect to each other. |
| `maximumClique(nodes, neighbors)` | The largest such group, such as the biggest LAN party. |
| `minimumCut(nodes, edges)` | The cheapest set of edges to remove to split the graph in two (Stoer–Wagner), as `(weight:, side:)`. `side` is one half; the other half is every other node. `edges` must list each edge from both ends. |
| `minimumCutUnweighted(nodes, neighbors)` | The same with every edge counting 1, such as "cut three wires to split the machine" (2023 day 25): `cut.side.length * (nodes.length - cut.side.length)`. |

`breadthFirstSearch`, `dijkstra` and `aStar` return a `PathSearchResult` that keeps every equally cheap route:

| Tool | Returns |
| --- | --- |
| `goalDistance` | Cost to the nearest goal. |
| `goals` | Every goal tied for the lowest cost, such as the end square reached facing two directions. |
| `path` / `pathTo(node)` | One cheapest path. |
| `allPathsTo(node)` | Every cheapest path. Can be huge. |
| `nodesOnShortestPaths()` | Every node on any cheapest path to the goals, such as "how many tiles are on a best path". |
| `distanceTo(node)` / `distances` | Shortest distance to one node, or all of them. |
| `predecessorsOf(node)` | The nodes just before `node` on cheapest paths. |

### Graph storage in `fs_graphs`

Only needed when a puzzle gives an explicit list of connections and a plain `Map<String, Set<String>>` isn't enough.

| Tool | What it is |
| --- | --- |
| `DirectedGraphAdjacencyList` | Each node mapped to the nodes it points to. `nodesNextTo(node)` works as an `edges` function. |
| `AdjacencyMatrix` | A table of edges with data in each cell. Supports directed and undirected edges and nodes with no edges. |
| `DirectedGraphEdgeList` / `UndirectedGraphEdgeList` | A set of `GraphEdge`s, each with optional data such as a weight. |
| `GraphNode(id:, data:)` | A node identified by a string id. |

### From `package:graphs`

Already downloaded because `fs_graphs` depends on it. To use it, add `graphs: ^2.3.2` under `dependencies` in `pubspec.yaml` and `import 'package:graphs/graphs.dart';` in the solution.

| Tool | Use it for |
| --- | --- |
| `topologicalSort(nodes, edges)` | Ordering things that must come before other things, such as page ordering rules. |
| `stronglyConnectedComponents(nodes, edges)` | Groups of nodes that can all reach each other. With two-way edges, these are the connected regions. |
| `transitiveClosure(nodes, edges)` | Everything reachable from each node. |
| `shortestPath(start, target, edges)` | One shortest unweighted path. `breadthFirstSearch` does more. |

## Lists, maps and strings

From `package:collection`, via `package:aoc/aoc.dart`:

| Tool | What it does |
| --- | --- |
| `.sum`, `.average`, `.max`, `.min` | On lists of numbers. |
| `.sorted((a, b) => a.compareTo(b))`, `.sortedBy((x) => key)` | Sorted copies. For `int` keys write `sortedBy<num>(...)`. |
| `.groupListsBy((x) => key)`, `.groupSetsBy(...)`, `.groupFoldBy(...)` | Group items by a key. |
| `.mapIndexed((i, x) => ...)`, `.whereIndexed(...)`, `.forEachIndexed(...)` | Work with each item and its index. |
| `.slices(n)` | Chunks of `n` items. |
| `.splitBefore(...)`, `.splitAfter(...)`, `.splitBetween(...)` | Split a list where a condition holds. |
| `.flattened` | A list of lists as one list. |
| `.firstWhereOrNull(...)` | The first match, or `null`. |
| `HeapPriorityQueue` | A priority queue, for writing your own Dijkstra-style search. |
| `binarySearch`, `lowerBound` | Search a sorted list. |
| `ListEquality`, `DeepCollectionEquality` | Compare lists and nested collections by value. |

This repo's own sequences, also available alone with `import 'package:aoc/iterables.dart';`:

| Tool | What it does |
| --- | --- |
| `range(stop)`, `range(start, stop, step)` | `int`s from `start` up to, but not including, `stop`, like Python. A negative `step` counts down: `range(10, 0, -3)` is `10, 7, 4, 1`. |
| `cycle(list)` | Repeats a list forever, such as turns that start over when they run out. Stop with `take` or `elementAt`. |
| `pairwise(list)` | Each item paired with the next: `pairwise([1, 4, 9])` is `(1, 4), (4, 9)`, like Python's `itertools.pairwise`. For every pair use `pairs`. Works on `cycle` when stopped with `take`. |
| `windows(list, size)` | Every run of `size` neighbouring items, sliding by one: `windows([1, 2, 3, 4], 3)` is `[1, 2, 3], [2, 3, 4]`. Use for rolling sums or n characters in a row. Works on `cycle` when stopped with `take`. |
| `iterate(seed, next)` | `seed`, `next(seed)`, `next(next(seed))`... forever. `iterate(state, step).elementAt(100)` is a simulation after 100 steps. |
| `extent(list)` | `(min:, max:)` in one pass, such as a bounding box. |

Built into Dart:

| Tool | What it does |
| --- | --- |
| `for (final (i, x) in list.indexed)` | Each item with its index. |
| `IterableZip([a, b])` | Pairs up items from several lists, from `package:collection`. |
| `minBy<String, num>(words, (w) => w.length)`, `maxBy<...>(...)` | The item with the smallest or largest key, from `package:collection`. Give the types; Dart can't infer them from the lambda. |
| `s.trim().isEmpty` | Whether a string is empty or only whitespace. |
| `s.split('').reversed.join()` | A string reversed. |
| `s.padLeft(width, fill)`, `s.padRight(...)` | A string padded to `width`. |

## Math and sequences

Also available alone with `import 'package:aoc/math.dart';`.

### Number theory and sequences

| Tool | What it does |
| --- | --- |
| `gcd(a, b)` / `lcm(a, b)` | Greatest common divisor and least common multiple. Never negative; `lcm(0, x)` is `0`. |
| `gcdAll(values)` / `lcmAll(values)` | The same over a whole list. `lcmAll` is the "when do all the loops line up" answer, such as several ghosts each walking their own loop. Throws on an empty list. |
| `chineseRemainder([(remainder, modulus), ...])` | The numbers that leave each remainder for each modulus, as one `(remainder:, modulus:)`, such as the first time every bus or disc lines up. Moduli don't need to be coprime. Returns `null` when no number fits. Uses `BigInt` inside, so large moduli don't overflow. |
| `nextValue(values)` / `previousValue(values)` | The value after the end, or before the start, of a sequence, found by taking differences until they are all zero. For "predict the next reading" puzzles. |
| `interpolateAt(points, x)` | The value at `x` of the polynomial through the `(x, y)` points, computed exactly. Three samples fit a quadratic, so you can measure a growing count at a few small steps and jump to a huge one. |

Dart already has the rest of modular arithmetic, so it isn't wrapped: `a.modPow(e, m)`, `a.modInverse(m)`, and `a % m`, which is never negative when `m` is positive. `BigInt` has the same methods.

### Cycles

Part of `package:aoc/iterables.dart`.

| Tool | What it does |
| --- | --- |
| `findCycle(states, key:)` | Where a sequence of states first repeats, as `(start:, length:)`: `start` is when the repeated state was first seen, `length` is how long the loop is. `null` if the states run out first. |
| `stateAfter(seed, next, steps, key:)` | The state after `steps` applications of `next`, jumping ahead once a state repeats. For "now do it 1,000,000,000 times" puzzles, such as spinning a board of rolling rocks. `next` must return a new state rather than change the old one. |

For both, `key` turns a state into something that compares by value, such as `key: (board) => board.toString()` for a board or list. Without it, states are compared with `==`.

## Counting and combinations

Also available alone with `import 'package:aoc/collections.dart';`.

| Tool | What it does |
| --- | --- |
| `memoize(function)` | Remembers each answer so a recursive count runs once per argument. For recursion declare first: `late final int Function((String, int)) count;` then `count = memoize(...)`. Pass several values as a record. Lists are not equal by value, so join them into a string first. Use for counting arrangements (2023 day 12 springs, 2024 day 11 stones, 2024 day 19 towels). |
| `Counter(items)` | How many times each item appears, like Python's `Counter`. A missing item counts 0. `add(item, n)`, `addItems(list)`, `total`. It is a `Map`, so `keys`, `entries` and `remove` work. Use for camel card hands (2023 day 7) and list similarity (2024 day 1). |
| `counter.mostCommon(n)` | `(item, count)` records, highest count first; ties keep first-seen order. Leave out `n` for all of them. |
| `counter.leastCommon(n)` | The same, lowest count first, such as the rarest IDs or letters. |
| `DefaultMap<K, V>(() => [])` | A map that makes a value the first time a key is looked up, like Python's `defaultdict`. `map[key].add(x)` groups without checking first; `map[key] += 1` counts. `containsKey` never adds a key. |
| `Ring(items)` | A fixed list whose end joins its start, so positions wrap: `ring[-1]` is the last item. `forward(a, b)`, `backward(a, b)` and `shortest(a, b)` count steps between positions; `stepsTo(item, from: i)` counts forward to the next match (a full lap if the only match is `i`, or 0 with `includeStart: true`); `rotated(i)` lists it starting at `i`. Use for circular lists, such as the digits of 2017 day 1. |
| `combinations(list, k)` | Every way to choose `k` items, ignoring order, in index order like Python. |
| `permutations(list, [k])` | Every ordering of `k` items, or of all of them. Grows very fast; fine for up to about 10 items. |
| `pairs(list)` | Every unordered pair `(a, b)` once, as records. Use for comparing every two antennas (2024 day 8) or galaxies (2023 day 11). |
| `product(lists)` | Every way to pick one item from each list. `product(List.filled(n, ['+', '*']))` tries every choice of operators (2024 day 7). |

These are all lazy: stop early with `take` or `firstWhere`. Each result is a new list you can keep or change.

## Ranges of numbers

Also available alone with `import 'package:aoc/ranges.dart';`.

For puzzles that map or split huge spans of numbers without listing every value, such as seed ranges (2023 day 5), part rating ranges (2023 day 19) or sensor coverage on a row (2022 day 15).

| Tool | What it does |
| --- | --- |
| `IntRange(start, end)` | The numbers from `start` up to, but not including, `end`: `IntRange(3, 7)` is `3, 4, 5, 6`. `start == end` is empty; `end < start` throws. Printed as `[3, 7)`. |
| `IntRange.inclusive(first, last)` | The same range from its first and last number: `IntRange.inclusive(3, 6)`. |
| `IntRange.ofLength(start, length)` | The same range from a start and a count, as in a `79 14` seed pair. |
| `length`, `isEmpty`, `last` | How many numbers, whether there are none, and the largest one (`last` throws when empty). |
| `contains(value)`, `overlaps(other)` | Whether a number is inside; whether two ranges share a number (touching ranges do not). |
| `intersect(other)` | The shared part, or `null` when there is none. |
| `subtract(other)` | The 0, 1 or 2 pieces left after taking `other` out. |
| `shift(offset)` | The range moved by `offset`. |
| `splitAt(value)` | `(below, atOrAbove)` cut at `value`, with `null` for an empty side. Fits rules like `x<1351`. |
| `values` | Every number in the range, for small ranges and brute force checks. |
| `mergeRanges(ranges)` | Sorted, with overlapping and touching ranges joined and empty ones dropped. The total covered is then the sum of the lengths. |
| `RangeShift(source: ..., offset: ...)` | A rule moving the numbers in `source` by `offset`. `RangeShift.fromAlmanac(dest, src, length)` reads a 2023 day 5 map line. |
| `applyShifts(ranges, shifts)` | One map step: parts inside a shift's source move by its offset, the rest pass through, and the result is merged. Call once per map; the lowest answer is then `result.first.start`. Assumes the sources don't overlap. |

## Geometry

Also available alone with `import 'package:aoc/geometry.dart';`.

### Polygons

For "how many tiles are inside this loop" puzzles. Pass the corners in order around the loop as `AbsoluteCoordinate`s; the edge from the last corner back to the first is implied.

| Tool | What it does |
| --- | --- |
| `twiceArea(corners)` | Twice the enclosed area (shoelace formula), so it stays a whole number. Either direction round works. |
| `polygonArea(corners)` | The enclosed area as a `double`, measured corner point to corner point. |
| `boundaryPoints(corners)` | How many grid points lie on the edges. Diagonal edges work too. |
| `interiorPoints(corners)` | How many grid points lie strictly inside (Pick's theorem). For a pipe loop (2023 day 10) this is the enclosed squares. |
| `interiorPoints(c) + boundaryPoints(c)` | A dug out lagoon including its trench (2023 day 18). |

### 3D points and boxes

| Tool | What it does |
| --- | --- |
| `Point3(x, y, z)` / `Point3.parse('1,2,3')` | A point in 3D. Works as a `Set` member or `Map` key. `+`, `-` and `* n` do arithmetic; `toString()` gives `1,2,3`. |
| `manhattanDistanceTo(other)` | Steps along the axes to another point. |
| `neighbours` | The 6 points sharing a face, such as for counting exposed lava faces (2022 day 18). |
| `Box3(a, b)` / `Box3.parse('1,0,1~1,2,1')` | A box of points with both corners included, like a brick in 2023 day 22. The corners can be given in either order; `min` and `max` are sorted. |
| `contains(point)` / `overlaps(box)` | Whether a point is in the box, or two boxes share a point. |
| `intersection(box)` | The shared box, or `null`. |
| `volume` / `points` | How many points the box holds, and each of them. |
| `shift(offset)` | The box moved: `brick.shift(Point3(0, 0, -1))` drops it one step. |

### Exact arithmetic and equations

For answers where `double` rounding goes wrong.

| Tool | What it does |
| --- | --- |
| `Fraction(numerator, denominator)` / `Fraction.fromInt(3, 4)` | An exact fraction over `BigInt`, always in lowest terms: `Fraction.fromInt(2, -4) == Fraction.fromInt(-1, 2)`. `+ - * /`, unary `-`, `<` and `compareTo` work; dividing by 0 throws. |
| `isInteger` / `toInt()` / `toBigInt()` / `toDouble()` | Whether it is a whole number, and conversions. `toInt()` throws unless it is a whole number that fits an `int`. |
| `solveLinearInts(rows)` / `solveLinearSystem(rows)` | Solves n equations in n unknowns, each row being the coefficients then the right hand side. A claw machine (2024 day 13) is `solveLinearInts([[94, 22, 8400], [34, 67, 5400]])`, giving `[80, 40]`. Returns `null` when there is no single answer. |
| `intersectPaths(p1, v1, p2, v2)` | Where the 2D paths `p + t * v` cross, as `(x:, y:, t1:, t2:)` fractions, or `null` when parallel. Check `t1 >= Fraction.zero` for "in the future" (2023 day 24). |

## Gotchas

- **`sortedBy` with `int` keys:** write `sortedBy<num>(...)`, because `int` is `Comparable<num>` rather than `Comparable<int>`.
