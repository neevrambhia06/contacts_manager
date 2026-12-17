import 'package:contacts_manager/core/utils/debouncer.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const delay = Duration(milliseconds: 350);

  test('runs only the last action, once the delay has passed', () {
    fakeAsync((async) {
      final debouncer = Debouncer(delay);
      final calls = <String>[];

      debouncer.run(() => calls.add('a'));
      async.elapse(const Duration(milliseconds: 300));
      debouncer.run(() => calls.add('ab'));
      async.elapse(const Duration(milliseconds: 349));
      expect(calls, isEmpty);

      async.elapse(const Duration(milliseconds: 1));
      expect(calls, ['ab']);

      async.elapse(const Duration(seconds: 5));
      expect(calls, ['ab']);
    });
  });

  test('runs both actions when they are far enough apart', () {
    fakeAsync((async) {
      final debouncer = Debouncer(delay);
      final calls = <String>[];

      debouncer.run(() => calls.add('a'));
      async.elapse(delay);
      debouncer.run(() => calls.add('b'));
      async.elapse(delay);

      expect(calls, ['a', 'b']);
    });
  });

  test('cancel drops the waiting action', () {
    fakeAsync((async) {
      var called = false;
      Debouncer(delay)
        ..run(() => called = true)
        ..cancel();
      async.elapse(const Duration(seconds: 1));

      expect(called, isFalse);
    });
  });
}
