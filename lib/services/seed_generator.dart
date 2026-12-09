import 'dart:math';

class SeedGenerator {
  static final Random _random = Random.secure();

  /// Generates a signed 64-bit integer represented as a decimal string.
  static String generate() {
    final high = _random.nextInt(1 << 31);
    final low = _random.nextInt(1 << 32);
    var value = (high << 32) | low;
    if (_random.nextBool()) value = -value;
    return value.toString();
  }
}
