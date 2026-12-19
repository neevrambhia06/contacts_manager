import 'dart:async';

import 'package:contacts_manager/core/error/failures.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_detail_screen.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_form_screen.dart';
import 'package:contacts_manager/features/contacts/presentation/screens/contact_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_contacts_repository.dart';
import '../test_app.dart';

void main() {
  late FakeContactsRepository repository;

  setUp(() => repository = FakeContactsRepository());

  Future<void> open(WidgetTester tester, [int id = 1]) =>
      openApp(tester, repository, path: '/contacts/remote-$id');

  /// Rows below the edge of the screen are not built, so tests of all rows
  /// need a screen that fits them.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows every field', (tester) async {
    useTallScreen(tester);
    repository.save([
      testContact(1, firstName: 'Ava').copyWith(
        lastName: 'Stone',
        email: 'ava@example.com',
        phone: '+81 965-431-3024',
        city: 'Phoenix',
        company: 'Dooley',
        birthDate: DateTime(1996, 5, 30),
        gender: 'female',
      ),
    ]);
    await open(tester);

    for (final text in [
      'Ava Stone',
      'ava@example.com',
      '+81 965-431-3024',
      'Phoenix',
      'Dooley',
      'May 30, 1996',
      'female',
      'Synced',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('—'), findsNothing);
  });

  testWidgets('shows a dash for each missing field', (tester) async {
    useTallScreen(tester);
    repository.savePage(1, 1);
    await open(tester);

    expect(find.text('—'), findsNWidgets(6));
  });

  testWidgets('a contact that waits to sync', (tester) async {
    repository.save([testContact(1).copyWith(syncStatus: SyncStatus.pending)]);
    await open(tester);

    expect(find.text('Waiting to sync'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('a contact that failed to sync can be retried', (tester) async {
    repository.save([testContact(1).copyWith(syncStatus: SyncStatus.failed)]);
    await open(tester);

    expect(
      find.text('Sync failed — will retry when you edit or tap Retry'),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    expect(repository.retryCalls, 1);
  });

  testWidgets('Edit opens the form', (tester) async {
    repository.savePage(1, 1);
    await open(tester);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    expect(find.byType(ContactFormScreen), findsOneWidget);
  });

  group('delete', () {
    setUp(() => repository.savePage(1, 3));

    Future<void> tapDelete(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
    }

    testWidgets('asks first, then returns to a list without the contact', (
      tester,
    ) async {
      await open(tester, 2);
      await tapDelete(tester);
      expect(find.text('Delete Contact 2?'), findsOneWidget);
      expect(find.text("This can't be undone."), findsOneWidget);
      expect(repository.deleted, isEmpty);

      await tester.tap(find.text('Delete'));
      // Every frame on the way back to the list.
      for (var i = 0; i < 50; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('Contact not found'), findsNothing);
      }
      await tester.pumpAndSettle();

      expect(repository.deleted, ['remote-2']);
      expect(find.byType(ContactDetailScreen), findsNothing);
      expect(find.byType(ContactListScreen), findsOneWidget);
      expect(find.text('Contact 1'), findsOneWidget);
      expect(find.text('Contact 2'), findsNothing);
    });

    testWidgets('can be cancelled', (tester) async {
      await open(tester, 2);
      await tapDelete(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(repository.deleted, isEmpty);
      expect(find.byType(ContactDetailScreen), findsOneWidget);
    });

    testWidgets('cannot be started again while it runs', (tester) async {
      final saved = Completer<void>();
      repository.onChange = () => saved.future;
      await open(tester, 2);
      await tapDelete(tester);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      await tapDelete(tester);
      expect(find.byType(AlertDialog), findsNothing);

      saved.complete();
      await tester.pumpAndSettle();
      expect(repository.deleted, ['remote-2']);
    });

    testWidgets('a failure keeps the contact and says so', (tester) async {
      repository.onChange = () async => throw const CacheFailure();
      await open(tester, 2);
      await tapDelete(tester);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(
        find.text("Couldn't access the contacts on this device"),
        findsOneWidget,
      );
      expect(find.text('Contact 2'), findsOneWidget);
    });
  });

  testWidgets('a contact that does not exist', (tester) async {
    await openApp(tester, repository, path: '/contacts/nonsense');

    expect(find.text('Contact not found'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ContactListScreen), findsOneWidget);
    expect(find.byType(ContactDetailScreen), findsNothing);
  });

  testOnSmallScreens('odd contacts and their delete dialog fit', (
    tester,
  ) async {
    repository.save(oddContacts);
    for (final contact in oddContacts) {
      await openApp(tester, repository, path: '/contacts/${contact.localId}');
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
