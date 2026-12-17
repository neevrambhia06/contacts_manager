import 'package:contacts_manager/app/app.dart';
import 'package:contacts_manager/core/error/failures.dart';
import 'package:contacts_manager/core/network/connectivity_service.dart';
import 'package:contacts_manager/features/contacts/data/repositories/contacts_repository_impl.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_detail_screen.dart';
import 'package:contacts_manager/features/contacts/presentation/widgets/contact_list_skeleton.dart';
import 'package:contacts_manager/features/contacts/presentation/widgets/contact_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_contacts_repository.dart';

void main() {
  late FakeContactsRepository repository;

  setUp(() => repository = FakeContactsRepository());

  Future<void> open(WidgetTester tester, {bool isOnline = true}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contactsRepositoryProvider.overrideWithValue(repository),
          isOnlineProvider.overrideWith((ref) => Stream.value(isOnline)),
        ],
        child: const ContactsApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows a skeleton while loading, then the contacts', (
    tester,
  ) async {
    repository.onLoadNextPage = () async {
      await Future<void>.delayed(const Duration(seconds: 5));
      repository.savePage(1, 5);
      return false;
    };
    await open(tester);
    expect(find.byType(ContactListSkeleton), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(ContactListSkeleton), findsNothing);
    expect(find.text('Contact 1'), findsOneWidget);
  });

  testWidgets('no contacts', (tester) async {
    await open(tester);

    expect(find.text('No contacts yet'), findsOneWidget);
    expect(find.text('Add contact'), findsOneWidget);
  });

  testWidgets('first run offline says so, and Retry loads', (tester) async {
    repository.onLoadNextPage = () async => throw const NetworkFailure();
    await open(tester, isOnline: false);
    expect(
      find.text("You're offline. Connect to load contacts"),
      findsOneWidget,
    );

    repository.onLoadNextPage = () async {
      repository.savePage(1, 5);
      return false;
    };
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Contact 1'), findsOneWidget);
  });

  testWidgets('first run with a server error', (tester) async {
    repository.onLoadNextPage = () async => throw const ServerFailure(500);
    await open(tester);

    expect(find.text('The server had a problem (500)'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('scrolling near the end loads the next page', (tester) async {
    repository.savePage(1, 20);
    await open(tester);
    expect(repository.loadCalls, 0);

    repository.onLoadNextPage = () async {
      repository.savePage(21, 40);
      return true;
    };
    await tester.drag(find.byType(ListView), const Offset(0, -1300));
    await tester.pumpAndSettle();

    expect(repository.loadCalls, 1);
  });

  testWidgets('a page that does not fill the screen loads the next one', (
    tester,
  ) async {
    var last = 0;
    repository.onLoadNextPage = () async {
      repository.savePage(last + 1, last + 2);
      last += 2;
      return last < 6;
    };

    await open(tester);

    expect(find.text('Contact 6'), findsOneWidget);
  });

  group('footer when the next page fails', () {
    Future<void> openAndScrollToEnd(
      WidgetTester tester, {
      required bool isOnline,
    }) async {
      repository
        ..savePage(1, 20)
        ..onLoadNextPage = () async => throw const NetworkFailure();
      await open(tester, isOnline: isOnline);
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      // The footer only fits on the screen after it appeared.
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
    }

    testWidgets('online: can be retried, and the rows stay', (tester) async {
      await openAndScrollToEnd(tester, isOnline: true);

      expect(find.text("Couldn't load more"), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Contact 20'), findsOneWidget);
    });

    testWidgets('offline: says the saved contacts are shown', (tester) async {
      await openAndScrollToEnd(tester, isOnline: false);

      expect(
        find.text("You're offline — showing saved contacts"),
        findsOneWidget,
      );
      expect(find.text('Contact 20'), findsOneWidget);
    });
  });

  testWidgets('pull to refresh offline ends with a message', (tester) async {
    repository
      ..savePage(1, 20)
      ..onRefresh = () async => throw const NetworkFailure();
    await open(tester, isOnline: false);

    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text("You're offline"), findsOneWidget);
    expect(find.byType(RefreshProgressIndicator), findsNothing);
    expect(find.text('Contact 1'), findsOneWidget);
  });

  group('sync banner', () {
    setUp(() => repository.savePage(1, 5));

    testWidgets('failed changes can be retried', (tester) async {
      repository.setSyncStatus(
        failed: 2,
        pending: (count: 1, isConnectionDown: true),
      );
      await open(tester);

      expect(find.text('2 changes failed to sync'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(repository.retryCalls, 1);
    });

    testWidgets('changes waiting while offline', (tester) async {
      repository.setSyncStatus(pending: (count: 1, isConnectionDown: false));
      await open(tester, isOnline: false);

      expect(find.text('1 change waiting for connection'), findsOneWidget);
    });

    testWidgets('changes waiting on a network that does not reach the server', (
      tester,
    ) async {
      repository.setSyncStatus(pending: (count: 3, isConnectionDown: true));
      await open(tester);

      expect(find.text('3 changes waiting for connection'), findsOneWidget);
    });

    testWidgets('is hidden while changes are simply being sent', (
      tester,
    ) async {
      repository.setSyncStatus(pending: (count: 3, isConnectionDown: false));
      await open(tester);

      expect(find.textContaining('waiting for connection'), findsNothing);
    });
  });

  group('search', () {
    setUp(() => repository.savePage(1, 5));

    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
    }

    testWidgets('shows matches, and clearing shows the list again', (
      tester,
    ) async {
      await open(tester);

      await search(tester, 'contact 3');
      expect(find.byType(ContactTile), findsOneWidget);
      expect(find.text('Offline results'), findsNothing);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.byType(ContactTile), findsNWidgets(5));
    });

    testWidgets('no match', (tester) async {
      await open(tester);

      await search(tester, 'xyz');

      expect(find.text('No contacts match "xyz"'), findsOneWidget);
    });

    testWidgets('offline shows saved matches with a hint', (tester) async {
      repository.onSearchRemote = (_) async => const NetworkFailure();
      await open(tester, isOnline: false);

      await search(tester, 'contact 3');

      expect(find.byType(ContactTile), findsOneWidget);
      expect(find.text('Offline results'), findsOneWidget);
    });
  });

  testWidgets('tapping a contact opens it', (tester) async {
    repository.savePage(1, 5);
    await open(tester);

    await tester.tap(find.text('Contact 2'));
    await tester.pumpAndSettle();

    final screen = tester.widget<ContactDetailScreen>(
      find.byType(ContactDetailScreen),
    );
    expect(screen.localId, 'remote-2');
  });

  testWidgets('odd contacts fit on a small screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    repository
      ..save([
        testContact(
          1,
          firstName: 'Wolfeschlegelsteinhausenberger' * 5,
        ).copyWith(
          email: '${'long' * 30}@example.com',
          syncStatus: SyncStatus.failed,
        ),
        testContact(2, firstName: '👩‍👩‍👧 محمد\n李'),
        testContact(3, firstName: ''),
      ])
      ..setSyncStatus(failed: 1);

    // An overflow would throw here and fail the test.
    await open(tester);

    expect(find.byTooltip('Sync failed'), findsOneWidget);
    expect(find.text('—'), findsWidgets);
  });

  testWidgets('shows initials when the photo cannot load', (tester) async {
    // Image.network always fails in widget tests.
    repository.save([
      testContact(
        1,
        firstName: 'Ava',
      ).copyWith(lastName: 'Stone', imageUrl: 'https://example.com/a.png'),
    ]);
    await open(tester);

    expect(find.text('AS'), findsOneWidget);
  });
}
