import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../features/contacts/fake_contacts_repository.dart';
import '../features/contacts/test_app.dart';

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  Brightness shown(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold))).brightness;

  testWidgets('follows the device until the user chooses', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openApp(tester, FakeContactsRepository());
    expect(shown(tester), Brightness.dark);

    await tester.tap(find.byTooltip('Use light theme'));
    await tester.pumpAndSettle();
    expect(shown(tester), Brightness.light);
  });

  testWidgets('the choice is still there after a restart', (tester) async {
    await openApp(tester, FakeContactsRepository());
    await tester.tap(find.byTooltip('Use dark theme'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox()); // Closes the app.
    await openApp(tester, FakeContactsRepository());

    expect(shown(tester), Brightness.dark);
  });
}
