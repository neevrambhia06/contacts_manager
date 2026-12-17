import 'dart:math';

/// How long to wait before trying again: 2s, 4s, 8s... up to 5 minutes.
class BackoffCalculator {
  BackoffCalculator([Random? random]) : _random = random ?? Random();

  static const _first = Duration(seconds: 2);
  static const _longest = Duration(minutes: 5);

  final Random _random;

  /// [attempts] is how many times it had failed before this failure, so the
  /// first failure waits 2 seconds.
  Duration delayFor(int attempts) {
    final delay = min(
      // 2.0 and not 2, because a large power of an int overflows.
      _first.inMilliseconds * pow(2.0, attempts),
      _longest.inMilliseconds,
    );
    // Up to 20% shorter or longer, so that many devices coming back online
    // together do not all retry at the same moment.
    final jitter = 0.8 + _random.nextDouble() * 0.4;
    return Duration(milliseconds: (delay * jitter).round());
  }
}
