// ignore_for_file: avoid_function_literals_in_foreach_calls

import 'package:aoc/aoc.dart';

// Exports every generated day. Unused until the first day is listed below.
// ignore: unused_import
import 'solutions/index.dart';

/// The days to run, in day order. `dart run day_generator.dart <day>` adds
/// each new day here. Comment a day out to stop running it.
final days = <GenericDay<Object?>>[];

void main(List<String> args) {
  if (args.any((arg) => arg.isHelperArgument())) {
    printHelper();
    return;
  }
  final onlyShowLast = !args.any((arg) => arg.isAllArgument());
  final sample = args.any((arg) => arg.isSampleArgument());

  if (days.isEmpty) {
    print(
      'No days to run yet. Generate one with '
      '`dart run day_generator.dart <day>`, which also adds it to `days` '
      'in main.dart.',
    );
    return;
  }

  onlyShowLast
      ? days.last.printSolutions(sample: sample)
      : days.forEach((day) => day.printSolutions(sample: sample));
}

void printHelper() {
  print(
    '''
Usage: dart main.dart <command>

Global Options:
  -h, --help    Show this help message
  -a, --all     Show all solutions
  -s, --sample  Run on the examples in input/aocDD_examples.txt instead of
                the real input, checking each against its answer. Days
                without that file use aocDD_sample.txt (and
                aocDD_sample2.txt for part 2)
''',
  );
}

extension ArgsMatcher on String {
  bool isHelperArgument() {
    return this == '-h' || this == '--help';
  }

  bool isAllArgument() {
    return this == '-a' || this == '--all';
  }

  bool isSampleArgument() {
    return this == '-s' || this == '--sample';
  }
}
