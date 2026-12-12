<img src="https://github.com/dart-lang.png" width="160" align="right" alt="Dart Logo">

# AdventOfCode-Starter-Dart

This is a Starter project for [AdventOfCode](https://adventofcode.com), written in `Dart`. Feel free to use it for your own adventures with the christmas-themed puzzles!

See [TOOLS.md](TOOLS.md) for a list of every helper available to solutions: input parsing, boards, graph searches and more.

The helpers are a Dart package in `lib/`. Solutions and tests use them with `import 'package:aoc/aoc.dart';`.

## How to use

Feel free to fork this repository to use it as a starting point for your own solutions.

### Boilerplate Generation

In the root of your directory, run

```console
dart run day_generator.dart <day>
```

It downloads the input for the latest event: this year's from December on, otherwise last year's. For an older event, add the year, for example `dart run day_generator.dart 5 --year 2024`.

This will request your session token if it has not been stored previously. More info can be found in the [Session token](<#session-token>) section.

This will create an input and test file and a solution file with all the needed boilerplate to have a quick start. It also adds the solution to the corresponding index file, so the solution get imported into `main` automatically.

### Session token

When running the `day_generator.dart` script for the first time, you will be asked to provide your session token. This is needed to automatically download your input files. If you need to do this manually for any reason, you can find the instructions below.

Please visit the [AdventOfCode](https://adventofcode.com) site and log in.

After that, get your session token from the cookie:

- Open DevTools (F12)
- "Application" -> Cookies -> <https://adventofcode.com>
- Copy the value of the `session` cookie

By default, the session token is stored in `.dart_tool/aoc/.session_token`. You can either store it there manually, or run the `day_generator.dart` script and paste it when prompted.

### Main

**The generator adds each new day to the `days` list in `main.dart`.** Comment a day out there to stop running it.

Running main automatically prints either all your solutions, or just the last one, depending on your settings.

It also measures the time it takes to run each solution, and prints it to the console.

You can run the main file by running

```console
dart run main.dart
```

in the root of your directory.

By default the main file will only show the last solution. If you want to see all of them, you can use the `-a` or `--all` flag.
You can list all the command line arguments by using the `-h` or `--help` flag.

### Real input and examples

Each day has two input files:

- `input/aocDD.txt` is your puzzle input, downloaded by the generator, exactly as Advent of Code gives it.
- `input/aocDD_examples.txt` holds every example from the puzzle text, with its answer. The generator creates it with instructions at the top. Paste each example under a marker line giving its part and answer:

  ```text
  >>> part 1: 16
  obbvb
  >>> part 1: 11
  roygbv
  >>> part 2: 33
  obbvb
  ```

  A marker is a whole line: `>>> part `, the part number, then `:` and the answer. Add as many examples as the puzzle gives, and part 2's when it opens. A marker with no answer yet is skipped. Notes above the first marker are ignored.

Switch between them without copying files:

```console
dart run main.dart            # your real input
dart run main.dart --sample   # every example, with ✓ or ✗ against its answer
```

Days made before the examples file existed have `input/aocDD_sample.txt` (and `aocDD_sample2.txt` for a different part 2 example) instead. Those still work: `--sample` and `useSampleInput()` read them when a day has no examples file.

### Tests

A test file is automatically generated for each day. Every example in `input/aocDD_examples.txt` becomes its own test, named like `Part 1 example 2`, so adding an example never means editing the test. The file also has tests for both parts of your real input.

All you have to do is **paste the examples with their answers, and fill in your real answers at the top of the test file once solved.**

---

## What the helpers solve

Every helper's doc comment says what kinds of puzzles it is for, using the words you would search for, and each source file starts with a `// Search terms:` line. To find a helper, search the code, for example `grep -rni "shortest path" lib/src`. [TOOLS.md](TOOLS.md) lists every method.

### Naming conventions

When using the Boilerplate generator, everything is done for you automatically. However, if you create a solution or input file by yourself: make sure it has a 2-digit number. Concretely, pad days 1-9 as `day01.dart` for solutions and `aoc01.txt` for input.

### Running a day

`import 'package:aoc/runner.dart';`

| Class or function | Problems it solves |
| --- | --- |
| `GenericDay<T>` | The base of every day's solution: reads the input file, lets tests swap in the example input, and prints timed answers to both parts. `T` is the type `parseInput()` returns, such as `List<int>` or `Board<String>`. |
| `InputUtil` | Reading a day's input file, or the example input in tests, and splitting it into lines, words, numbers, paragraphs (2024 day 5), comma separated values (2023 day 15) or a grid. |


### Parsing the input

`import 'package:aoc/parsing.dart';`

| Class or function | Problems it solves |
| --- | --- |
| `splitLines` | Inputs with one record per line, which is most puzzles. |
| `splitParagraphs` | Inputs split into sections by blank lines, such as ordering rules then updates (2024 day 5) or each elf's calories (2022 day 1). |
| `splitWords` | Space separated words and numbers, such as a hand and its bid (2023 day 7). |
| `extractInts` | Pulling numbers out of text, such as robot positions and velocities (2024 day 14) or section ranges like `2-4,6-8` (2022 day 4). |
| `extractIntsPerLine` | Several numbers per line that belong together, such as robot positions and velocities (2024 day 14) or level reports (2024 day 2). |
| `extractBracketed` | Tokens wrapped in brackets, such as the sequences inside `[...]` in IPv7 addresses (2016 day 7) or program weights in `(...)` (2017 day 7). |
| `matchEachLine` | Regex parsing of structured lines, such as valves and tunnels (2022 day 16) or workflow rules (2023 day 19); fails on the first line that doesn't match. |
| `splitCells` | Grids of characters or digits, such as tree heights (2022 day 8). |
| `ParseUtil` | Lists of numbers one per line, such as depth readings (2021 day 1), and binary strings, such as the diagnostic report (2021 day 3) or seat codes (2020 day 5). |


### Grids

`import 'package:aoc/grid.dart';`

| Class or function | Problems it solves |
| --- | --- |
| `Board<T>` | Any puzzle whose input is a 2D grid, map or matrix of characters or digits: walking a guard around a map until it leaves (2024 day 6), a word search (2024 day 4), or a shortest path through a maze. |
| `boardFromLines`, `digitBoardFromLines` | Turning a map, maze or digit grid in the input into a board in one step (2024 day 6, 2024 day 10). |
| `Board.positionsOf`, `Board.positionsOfAll` | Finding start squares and markers: every trailhead `0` on a map (2024 day 10), or antennas grouped by frequency to find antinodes (2024 day 8). |
| `Board.adjacent`, `Board.neighbours` | Looking at the squares around a square. `adjacent` gives 4 neighbours for flood fills and regions (2021 day 9 basins, 2024 day 12 garden plots). `neighbours` adds diagonals, for numbers touching a symbol (2023 day 3) or flashing octopuses (2021 day 11). |
| `Board.edges` | Shortest path (fewest steps) and reachability with BFS on a grid or maze: climbing at most one higher (2022 day 12), trails that rise by 1 each step (2024 day 10). |
| `Board.weightedEdges` | Cheapest path with Dijkstra or A* when each square has a cost: lowest total risk through a cave (2021 day 15). |
| `IntegerBoard` (`IntegerBoard.fromString`) | Parsing and working with grids of digits: height maps (2021 day 9, 2024 day 10), risk levels (2021 day 15), octopus energy (2021 day 11). |
| `AbsoluteCoordinate`, `OffsetCoordinate`, `Coordinate` | Grid coordinates (row and column) and the steps between them: visited squares, search states, and repeating the gap between two antennas (2024 day 8). |
| `CoordinatePair` | Counting each unordered pair of squares once: pairs of antennas (2024 day 8), distances between galaxies (2023 day 11). |
| `StepCoordinate` | Searches where the step count is part of the state: garden plots reachable in exactly 64 steps (2023 day 21). |
| `Direction` | Up, right, down and left with turning: a guard turning right at obstacles (2024 day 6), a maze where turning costs extra (2024 day 16), and move lists like `^>v<` (2024 day 15) or `R 4` (2022 day 9). |
| `OffsetOutboundTransition`, `Transition` | Tracking something walking a grid and its heading: a guard (2024 day 6), spotting a loop when it repeats a square and direction, and robots that wrap around the edges (2024 day 14, `moveBy`). |
| `SquareTransitionDefs`, `EntryExitsTransitionDef`, `OffsetInboundTransition` | Beams and lasers bent by mirrors and splitters: counting the squares a light beam energizes (2023 day 16). |
| `transposed()` | Transposes a grid so a column search becomes a row search. Finds a vertical mirror line with row code, as in 2023 day 13. |
| `rotatedClockwise()`, `rotatedCounterClockwise()` | Rotates a grid 90 degrees so code for one direction works for all four. Tilts rocks north, west, south and east in 2023 day 14, and tries tile orientations in 2020 day 20. |
| `flippedLeftRight()`, `flippedUpDown()` | Flips or mirrors a grid. With the rotations, tries all 8 orientations of a tile or pattern, as in 2020 day 20 (image tiles) and 2017 day 21 (enhancement rules). |
| `wrap()`, `valueWrapped()` | Wraps a position around a map that repeats (modulo its size). Counts trees on a toboggan slope in 2020 day 3. |
| `repeatingEdges()` | Breadth-first search on an infinite tiled grid. Counts garden plots reachable as the map repeats in 2023 day 21 part 2. |
| `SparseBoard` | A sparse, unbounded grid stored as a map of points, with negative coordinates allowed. Holds galaxies in 2023 day 11 and spreading elves in 2022 day 23. |
| `SparseBoard.bounds`, `SparseBoard.render()` | Bounding box and printing of a sparse grid. Counts empty ground in the rectangle in 2022 day 23, and reads letters drawn by dots in 2021 day 13. |
| `floodFill()` | Flood fill to find one connected area, or the squares inside or outside a loop. Finds a garden plot in 2024 day 12 and tiles enclosed by the pipe loop in 2023 day 10 part 2. |
| `perimeterOf()`, `sidesOf()` | Perimeter (fence length) and number of sides or corners of a shape. Prices fences in 2024 day 12 parts 1 and 2. |
| `regions()`, `Region` | Splits a grid into connected components of the same letter, each with area, perimeter and sides. Fences every garden plot in 2024 day 12. |

### Graphs

`import 'package:fs_graphs/fs_graphs.dart';`

| Class or function | Problems it solves |
| --- | --- |
| `breadthFirstSearch` | Fewest steps through a maze or graph when every move costs the same, and everything reachable within n steps. |
| `dijkstra` | Cheapest path when moves cost different amounts, including search states such as `(square, facing)` where turning costs extra (2024 day 16). |
| `aStar` | The same as `dijkstra`, faster when you can estimate the cost left, such as the Manhattan distance to the goal. |
| `PathSearchResult` | Every equally cheap path from one search: counting the tiles on any best path (2024 day 16 part 2). |
| `longestSimplePath`, `contractGraph` | The longest hike that never revisits a square, after shrinking corridors to single edges (2023 day 23). |
| `maximalCliques`, `maximumClique` | The biggest group where everyone is connected to everyone, such as the LAN party (2024 day 23). |
| `minimumCut`, `minimumCutUnweighted` | The fewest wires to cut to split a network in two (Stoer–Wagner minimum cut), such as the three wires of 2023 day 25. |

### Sequences and cycles

`import 'package:aoc/iterables.dart';`

| Class or function | Problems it solves |
| --- | --- |
| `range` | Looping over rows, columns or step counts, counting up, down or by a step size, like Python's `range`. |
| `cycle` | Instructions that start over when they run out, such as left/right turns (2023 day 8) or frequency changes repeated until a total is seen twice (2018 day 1). |
| `pairwise` | Comparing each item with the next, such as depth readings that go up (2021 day 1), levels that only rise or fall by 1 to 3 (2024 day 2) or differences between values (2023 day 9). |
| `windows` | Sliding windows of any size, such as summing three readings at a time (2021 day 1) or finding the first 4 characters that are all different (2022 day 6). |
| `iterate` | Step by step simulations where each state follows from the last, such as counting lanternfish after 80 days (2021 day 6). |
| `extent` | Bounding boxes, such as the rectangle around the elves (2022 day 23) or spotting when moving points draw a message (2018 day 10). |
| `findCycle` | Detecting when a simulation repeats a state and how long the loop is, such as memory banks redistributed until a layout repeats (2017 day 6). |
| `stateAfter` | Running a repeating simulation a billion steps by skipping whole loops, such as dish spin cycles (2023 day 14) or the lumber area after 1000000000 minutes (2018 day 18). |

### Math

`import 'package:aoc/math.dart';`

| Class or function | Problems it solves |
| --- | --- |
| `gcd`, `gcdAll` | Reducing a step to its smallest whole-number size, such as which asteroids hide others along a line of sight (2019 day 10). |
| `lcm`, `lcmAll` | When several loops line up again, such as ghosts walking separate loops (2023 day 8) or moons repeating axis by axis (2019 day 12). |
| `chineseRemainder` | The first time several repeating schedules all hit their offsets, such as buses leaving at set offsets (2020 day 13) or spinning discs lining up (2016 day 15). |
| `nextValue`, `previousValue` | Predicting the next or previous number of a sequence from its differences, such as sensor histories (2023 day 9). |
| `interpolateAt` | Answers that grow like a polynomial: measure a few small steps, then jump to a huge one, such as garden plots reachable in 26501365 steps (2023 day 21). |


### Counting and combinations

`import 'package:aoc/collections.dart';`

| Class or function | Problems it solves |
| --- | --- |
| `memoize` | Caches a slow recursive count so each sub-problem runs once (memoization, dynamic programming). Used for 2023 day 12 (damaged spring arrangements), 2024 day 11 (stones after 75 blinks) and 2024 day 19 (towel designs). |
| `Counter` | Counts how often each item appears, like Python's `Counter`. Used to type camel card hands (2023 day 7), score list similarity (2024 day 1) and track lanternfish by timer (2021 day 6). |
| `Counter.mostCommon`, `Counter.leastCommon` | Ranks items by how often they appear, most or least frequent first, with an optional count. Used for the most and least common letter in each column (2016 day 6 parts 1 and 2). |
| `DefaultMap` | A map that fills in a starting value, like Python's `defaultdict`. Used to group antennas by frequency (2024 day 8) and list each computer's connections (2024 day 23). |
| `Ring` | Circular lists, where the end joins back to the start: wrapping positions, steps forward or backward between two positions, or steps to the next match. Used for comparing each digit with the next, or the one halfway around (2017 day 1). |
| `combinations` | Tries every group of a fixed size. Used to find two or three entries that sum to 2020 (2020 day 1). |
| `permutations` | Tries every order of a few items. Used for the shortest route through every city (2015 day 9) and amplifier phase settings (2019 day 7). |
| `pairs` | Compares every two things once. Used for galaxy distances (2023 day 11) and antenna antinodes (2024 day 8). |
| `product` | Tries every mix of choices, one per slot (cartesian product). Used to try every operator between numbers (2024 day 7). |


### Ranges of numbers

`import 'package:aoc/ranges.dart';`

| Class or function | Problems it solves |
| --- | --- |
| `IntRange` | An interval, range or span with too many numbers to list, moved by its two ends, such as 2023 day 5, billions of seeds through maps. Also checks overlap, containment and intersection, such as 2022 day 4, comparing the sections two elves must clean. |
| `IntRange.splitAt` | Splits a range on a rule like `x < 1351` that sends part each way, such as 2023 day 19, counting every part rating a workflow accepts. |
| `IntRange.subtract` | Subtracts one interval from another and keeps the rest, such as 2023 day 5, where seeds outside a map line pass through unchanged. |
| `mergeRanges` | Merges intervals into their union to count coverage, such as 2022 day 15, the squares in one row where no beacon can be. Also finds gaps between merged ranges, such as 2016 day 20, the lowest IP address no firewall rule blocks. |
| `RangeShift` | One line of a map ranges puzzle that shifts a range by an offset, such as a 2023 day 5 almanac map. |
| `applyShifts` | Maps ranges through a chain of maps when there are too many numbers to list, such as 2023 day 5, following seed ranges through the almanac to the lowest location. |


### Geometry

`import 'package:aoc/geometry.dart';`

| Class or function | Problems it solves |
| --- | --- |
| `interiorPoints`, `boundaryPoints` | Count the tiles enclosed by a loop with Pick's theorem, such as the pipe loop in 2023 day 10. Add the boundary to get a dug out lagoon's size, such as 2023 day 18. |
| `twiceArea`, `polygonArea` | Polygon area from its corners with the shoelace formula, such as the lagoon outline in 2023 day 18. |
| `Point3` | 3D cubes or voxels: surface area, neighbours and flood fill, such as the lava droplet in 2022 day 18. 3D Manhattan distance, such as the nanobots in 2018 day 23. |
| `Box3` | Falling and stacking bricks, such as 2023 day 22. Cuboid overlap, intersection and volume, such as switching cubes on and off in 2021 day 22. |
| `Fraction` | Exact rational arithmetic on huge numbers where doubles round wrong, such as the hailstones in 2023 day 24. |
| `solveLinearSystem`, `solveLinearInts` | Solve a system of linear equations exactly, such as the claw machine button presses in 2024 day 13 or the thrown rock in 2023 day 24 part 2. |
| `intersectPaths` | Find where two straight trajectories cross, such as the hailstone paths in 2023 day 24 part 1. |


### Other packages

`package:aoc/aoc.dart` imports all of the above at once, plus [`package:collection`](https://pub.dev/packages/collection), which adds `groupBy`, `sum`, `sortedBy`, `HeapPriorityQueue` and collection equality. Dart 3 records, such as `(int, int)`, cover pairs and triplets.

## Contributing

Contributing is greatly appreciated, just fork this project and create a Pull Request, or open an Issue!

# Happy Holidays

<img src="https://blogs.sap.com/wp-content/uploads/2020/11/EkaoQQTXEAMA4BN.jpg">
