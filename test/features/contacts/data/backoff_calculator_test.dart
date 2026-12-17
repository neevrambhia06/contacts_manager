import 'dart:math';

import 'package:contacts_manager/features/contacts/data/sync/backoff_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

/// Always returns [value], to control the jitter. 0.5 means none.
class FixedRandom implements Random {
  FixedRandom(this.value);

  final double value;

  @override
  double nextDouble() => value;

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  int nextInt(int max) => throw UnimplementedError();
}

void main() {
  Duration delay(int attempts, {double random = 0.5}) =>
      BackoffCalculator(FixedRandom(random)).delayFor(attempts);

  test('starts at 2 seconds and doubles', () {
    expect(
      [for (var attempts = 0; attempts < 5; attempts++) delay(attempts)],
      const [
        Duration(seconds: 2),
        Duration(seconds: 4),
        Duration(seconds: 8),
        Duration(seconds: 16),
        Duration(seconds: 32),
      ],
    );
  });

  test('is capped at 5 minutes', () {
    expect(delay(7), const Duration(seconds: 256));
    expect(delay(8), const Duration(minutes: 5));
    expect(delay(100), const Duration(minutes: 5));
  });

  test('jitter stays within 20% either way', () {
    expect(delay(2, random: 0), const Duration(milliseconds: 6400));
    expect(delay(2, random: 1), const Duration(milliseconds: 9600));

    final calculator = BackoffCalculator();
    for (var i = 0; i < 1000; i++) {
      expect(
        calculator.delayFor(2).inMilliseconds,
        inInclusiveRange(6400, 9600),
      );
    }
  });
}
