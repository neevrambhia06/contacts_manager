import 'package:contacts_manager/app/app.dart';
import 'package:contacts_manager/app/router.dart';
import 'package:contacts_manager/core/network/connectivity_service.dart';
import 'package:contacts_manager/features/contacts/data/repositories/contacts_repository_impl.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_contacts_repository.dart';

/// Starts the app on [path], with [repository] in place of the real one.
Future<void> openApp(
  WidgetTester tester,
  FakeContactsRepository repository, {
  String path = '/',
  bool isOnline = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        contactsRepositoryProvider.overrideWithValue(repository),
        isOnlineProvider.overrideWith((ref) => Stream.value(isOnline)),
      ],
      child: const ContactsApp(),
    ),
  );
  if (path != '/') {
    final element = tester.element(find.byType(ContactsApp));
    ProviderScope.containerOf(element).read(routerProvider).go(path);
  }
  await tester.pumpAndSettle();
}

/// Runs [body] on a 320x568 screen, upright and on its side, with text at
/// twice its size. An overflow ends up in `tester.takeException()`.
void testOnSmallScreens(String description, WidgetTesterCallback body) {
  for (final (name, size) in [
    ('portrait', const Size(320, 568)),
    ('landscape', const Size(568, 320)),
  ]) {
    testWidgets('$description on a small screen with large text, $name', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      // Becomes TextScaler.linear(2.0) for the whole app, dialogs included.
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await body(tester);
    });
  }
}

/// Contacts whose texts are likely to break a layout.
final oddContacts = [
  testContact(1, firstName: 'Wolfeschlegelsteinhausenberger' * 5).copyWith(
    email: '${'long' * 30}@example.com',
    syncStatus: SyncStatus.failed,
  ),
  testContact(2, firstName: '👩‍👩‍👧 محمد\n李'),
  testContact(3, firstName: ''),
  testContact(4, firstName: 'Zoë').copyWith(lastName: 'Ångström-Çelik'),
];
