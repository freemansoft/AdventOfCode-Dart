// ignore_for_file: avoid_function_literals_in_foreach_calls

import 'package:aoc/aoc.dart';

// Exports every generated day. Unused until the first day is listed below.
// ignore: unused_import
import 'solutions/index.dart';

/// The days to run, oldest first. After generating a day with
/// `dart run day_generator.dart <day>`, add it here, such as `Day01(),`.
final days = <GenericDay>[];

void main(List<String?> args) {
  var onlyShowLast = true;

  if (args.length == 1 && args[0].isHelperArgument()) {
    printHelper();
    return;
  }

  if (args.length == 1 && args[0].isAllArgument()) {
    onlyShowLast = false;
  }

  if (days.isEmpty) {
    print(
      'No days to run yet. Generate one with '
      '`dart run day_generator.dart <day>`, then add it to `days` in '
      'main.dart, such as `Day01(),`.',
    );
    return;
  }

  onlyShowLast
      ? days.last.printSolutions()
      : days.forEach((day) => day.printSolutions());
}

void printHelper() {
  print(
    '''
Usage: dart main.dart <command>

Global Options:
  -h, --help    Show this help message
  -a, --all     Show all solutions
''',
  );
}

extension ArgsMatcher on String? {
  bool isHelperArgument() {
    return this == '-h' || this == '--help';
  }

  bool isAllArgument() {
    return this == '-a' || this == '--all';
  }
}
