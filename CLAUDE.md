# Advent of Code in Dart

Solutions to Advent of Code puzzles, plus a toolkit of helpers in the `aoc` package (`lib/`) so solutions don't have to rewrite grids, parsing, searches and math each year.

## Humans write the solutions

Coding agents must not write code for any puzzle solution. Do not create, complete, edit or fix the puzzle logic in `solutions/dayDD.dart` or `test/dayDD_test.dart`, and do not give solution code or step-by-step solution pseudo-code for a specific puzzle in chat. The person solving the puzzle writes all of that themselves.

Agents may:

- work on the general toolkit in `lib/`, which isn't tied to any one puzzle, and on tooling such as `day_generator.dart` and `main.dart`;
- wire a day in without any puzzle logic, such as listing it in `main.dart` or pointing its test at the examples file;
- explain Dart, the toolkit, compiler errors and test failures;
- point to which helper fits a kind of problem, without writing the solution.

If asked to write or fix a solution, say that this repo doesn't allow it and offer one of the above instead.

## Before writing any helper code, search for one

The toolkit already covers most puzzle types. Before writing a grid walker, a search, a parser, a cache, an interval type or any other general helper inside a solution, search for an existing one:

- Every source file in `lib/src/` starts with a `// Search terms:` line, and every class and function has a doc comment saying what puzzles it is for ("Use it for ..."). Search by the kind of problem, for example:
  - `grep -rni "shortest path" lib/src`
  - `grep -rni "interval" lib/src`
  - `grep -rni "memoiz" lib/src`
  - `grep -rni "search terms" lib/src` to list every file's terms at once.
- [TOOLS.md](TOOLS.md) lists every helper and method, grouped by kind of problem.
- The "What the helpers solve" section of [README.md](README.md) has one row per class with example puzzles.
- Graph searches (BFS, Dijkstra, A*, longest path, cliques, minimum cut) come from `package:fs_graphs`, which lives in a separate repo, `freemansoft/fs-dart-tools`, and is pinned by commit in `pubspec.yaml`.

`import 'package:aoc/aoc.dart';` brings in everything: all the modules below, `fs_graphs` and `package:collection`.

## Layout

| Path | What it holds |
| --- | --- |
| `solutions/dayDD.dart` | One class per day extending `GenericDay`. |
| `test/dayDD_test.dart` | Example and real answers for each day. Helper tests live beside them in `test/`. |
| `input/aocDD.txt` | Puzzle inputs. Don't paste them into PRs or other public places. |
| `input/aocDD_examples.txt` | Every example from the puzzle, each under a `>>> part N: answer` line. Day tests run one test per example; `dart run main.dart --sample` checks each. Older days have `input/aocDD_sample.txt` (and `aocDD_sample2.txt`) instead, which still work. |
| `lib/aoc.dart` | Barrel that exports every module. |
| `lib/<module>.dart` | One barrel per module, such as `grid`, `parsing` and `math`. List `lib/` to see them all. |
| `lib/src/<module>/` | The code behind each barrel. |
| `day_generator.dart` | `dart run day_generator.dart <day>` creates a day's solution, test and input for the latest event; add `--year <year>` for an older one. |

## Commands

- `dart analyze` must report "No issues found!" (lints come from `very_good_analysis`).
- `dart test` runs every test; `dart test test/<file>_test.dart` runs one file.
- `dart run main.dart` runs the last day listed in `main.dart`; `-a` runs all of them, and `-s` / `--sample` runs the examples instead of the real input.

## Adding a helper

1. Put it in `lib/src/<module>/` and export it from that module's barrel, keeping exports sorted. Inside `lib/src`, import with `package:aoc/src/...`.
2. Give the file a `// Search terms:` line listing the words someone would search for, including synonyms and Python names such as `itertools` or `defaultdict`.
3. Give every public class and function a `///` doc comment: what it does, then "Use it for ..." with the kind of problem and a real puzzle (year and day) where you are sure of it. Keep lines within 80 characters.
4. Add tests in `test/`, using the puzzle's example input and answer where possible.
5. Add it to [TOOLS.md](TOOLS.md) and to the "What the helpers solve" table in [README.md](README.md).
6. Don't reuse a top-level name already exported by `package:collection` or `fs_graphs`; `dart analyze` reports clashes as ambiguous exports.

## Gotchas

- `sortedBy` with `int` keys needs `sortedBy<num>(...)`, because `int` is `Comparable<num>`.
- `memoize` and `findCycle` need keys with value equality: records, strings and ints work, but `List`s don't, so join them into a string first.
- This repository is a fork of `S-ecki/AdventOfCode-Starter-Dart`. Open pull requests against `freemansoft/AdventOfCode-Dart`, for example with `gh pr create --repo freemansoft/AdventOfCode-Dart`, never against the upstream starter.
