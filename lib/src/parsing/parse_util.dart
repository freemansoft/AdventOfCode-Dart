// Search terms: parse, int.parse, list of numbers, one number per line,
// strings to ints, binary, base 2, radix, bits, bit string.

/// Small parsing helpers.
///
/// Use it for inputs of plain numbers, one per line, or of binary numbers.
class ParseUtil {
  /// Each of [strings] parsed as an `int`.
  ///
  /// Use it for inputs of one number per line, such as the depth readings
  /// of 2021 day 1. Throws a [FormatException] when a string is not a whole
  /// number.
  static List<int> stringListToIntList(List<String> strings) {
    return strings.map(int.parse).toList();
  }

  /// The number written in binary (base 2) by [binary], such as `'101'`
  /// giving `5`.
  ///
  /// Use it for bit strings, such as the diagnostic report of 2021 day 3, or
  /// the seat codes of 2020 day 5 once the letters are swapped for 0 and 1.
  static int binaryToDecimal(String binary) {
    return int.parse(binary, radix: 2);
  }
}
