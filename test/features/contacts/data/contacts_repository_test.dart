import 'dart:convert';

import 'package:contacts_manager/core/error/exceptions.dart';
import 'package:contacts_manager/core/error/failures.dart';
import 'package:contacts_manager/core/network/connectivity_service.dart';
import 'package:contacts_manager/features/contacts/data/datasources/local/app_database.dart';
import 'package:contacts_manager/features/contacts/data/datasources/local/sync_meta_dao.dart';
import 'package:contacts_manager/features/contacts/data/datasources/local/sync_queue_dao.dart';
import 'package:contacts_manager/features/contacts/data/datasources/remote/contacts_remote_data_source.dart';
import 'package:contacts_manager/features/contacts/data/models/contact_dto.dart';
import 'package:contacts_manager/features/contacts/data/repositories/contacts_repository_impl.dart';
import 'package:contacts_manager/features/contacts/data/sync/sync_engine.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact_draft.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements ContactsRemoteDataSource {}

class MockConnectivity extends Mock implements ConnectivityService {}

class MockSyncEngine extends Mock implements SyncEngine {}

void main() {
  late AppDatabase db;
  late MockRemote remote;
  late MockConnectivity connectivity;
  late MockSyncEngine syncEngine;
  late ContactsRepositoryImpl repository;

  const ava = ContactDraft(firstName: 'Ava');
  const eva = ContactDraft(firstName: 'Eva', city: 'Pune');

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    remote = MockRemote();
    connectivity = MockConnectivity();
    syncEngine = MockSyncEngine();
    when(() => connectivity.isOnline).thenAnswer((_) async => true);
    when(() => syncEngine.flush()).thenAnswer((_) async {});
    repository = ContactsRepositoryImpl(db, remote, connectivity, syncEngine);
  });
  tearDown(() => db.close());

  /// Contacts with ids from [first] to [last].
  ContactsPage page(int first, int last, {required int total}) => (
    contacts: [
      for (var id = first; id <= last; id++)
        ContactDto(id: id, firstName: 'Contact $id'),
    ],
    total: total,
  );

  When<Future<ContactsPage>> whenFetching({required int skip}) =>
      when(() => remote.fetchPage(limit: 20, skip: skip));

  Future<List<String>> visibleNames() async => [
    for (final c in await repository.watchContacts(limit: 100).first)
      c.firstName,
  ];

  Future<SyncQueueItem?> queued(String localId) =>
      db.syncQueueDao.pendingFor(localId);

  Future<SyncStatus?> statusOf(String localId) async =>
      (await repository.getContact(localId))?.syncStatus;

  group('loadNextPage', () {
    test('saves each page, moves on, and stops at the total', () async {
      whenFetching(skip: 0).thenAnswer((_) async => page(1, 20, total: 25));
      whenFetching(skip: 20).thenAnswer((_) async => page(21, 25, total: 25));

      expect(await repository.loadNextPage(), isTrue);
      expect(await visibleNames(), hasLength(20));
      expect(await db.syncMetaDao.get(SyncMetaKey.nextSkip), 20);

      expect(await repository.loadNextPage(), isFalse);
      expect(await visibleNames(), hasLength(25));

      expect(await repository.loadNextPage(), isFalse);
      verify(() => remote.fetchPage(limit: 20, skip: any(named: 'skip')))
          .called(2);
    });

    test('a failure keeps the rows, and the page can be retried', () async {
      whenFetching(skip: 0).thenAnswer((_) async => page(1, 20, total: 25));
      await repository.loadNextPage();

      whenFetching(skip: 20)
          .thenAnswer((_) async => throw const NoConnectionException());
      await expectLater(
        repository.loadNextPage(),
        throwsA(isA<NetworkFailure>()),
      );
      expect(await visibleNames(), hasLength(20));

      whenFetching(skip: 20).thenAnswer((_) async => page(21, 25, total: 25));
      await repository.loadNextPage();
      expect(await visibleNames(), hasLength(25));
    });

    test('two calls at once share one request', () async {
      whenFetching(skip: 0).thenAnswer((_) async => page(1, 20, total: 25));

      await Future.wait([repository.loadNextPage(), repository.loadNextPage()]);

      verify(() => remote.fetchPage(limit: 20, skip: 0)).called(1);
    });
  });

  group('refresh', () {
    test('updates page one without moving paging back', () async {
      whenFetching(skip: 0).thenAnswer((_) async => page(1, 20, total: 60));
      whenFetching(skip: 20).thenAnswer((_) async => page(21, 40, total: 60));
      await repository.loadNextPage();
      await repository.loadNextPage();

      whenFetching(skip: 0).thenAnswer(
        (_) async => (
          contacts: [const ContactDto(id: 1, firstName: 'Renamed')],
          total: 60,
        ),
      );
      await repository.refresh();

      expect((await visibleNames()).first, 'Renamed');
      expect(await db.syncMetaDao.get(SyncMetaKey.nextSkip), 40);
    });

    test('offline fails at once without a request', () async {
      when(() => connectivity.isOnline).thenAnswer((_) async => false);

      await expectLater(repository.refresh(), throwsA(isA<NetworkFailure>()));
      verifyZeroInteractions(remote);
    });
  });

  group('searchRemote', () {
    When<Future<ContactsPage>> whenSearching(String query) => when(
      () => remote.search(
        query,
        limit: 20,
        skip: 0,
        cancelToken: any(named: 'cancelToken'),
      ),
    );

    test('saves matches, so watchSearch finds them', () async {
      whenSearching('contact').thenAnswer((_) async => page(90, 91, total: 2));

      expect(await repository.searchRemote(' contact '), isNull);

      final found = await repository.watchSearch('contact').first;
      expect(found.map((c) => c.remoteId), [90, 91]);
    });

    test('returns the failure and keeps local results', () async {
      await repository.createContact(ava);
      whenSearching('ava')
          .thenAnswer((_) async => throw const RequestTimeoutException());

      expect(await repository.searchRemote('ava'), isA<TimeoutFailure>());
      expect(await repository.watchSearch('ava').first, hasLength(1));
    });

    test('a new search cancels the previous one without a failure', () async {
      whenSearching('a').thenAnswer((invocation) async {
        // Like dio: waits, and throws once the token is cancelled.
        final token = invocation.namedArguments[#cancelToken] as CancelToken;
        await token.whenCancel;
        throw const RequestCancelledException();
      });
      whenSearching('ab').thenAnswer((_) async => page(1, 1, total: 1));

      final first = repository.searchRemote('a');
      final second = repository.searchRemote('ab');

      expect(await first, isNull);
      expect(await second, isNull);
    });

    test('a blank query sends nothing', () async {
      expect(await repository.searchRemote('  '), isNull);
      verifyZeroInteractions(remote);
    });
  });

  group('changes', () {
    test('create saves a pending contact on top and queues it', () async {
      await db.contactsDao.upsertFromServer([
        const ContactDto(id: 1, firstName: 'Server'),
      ]);

      final localId = await repository.createContact(ava);

      final contact = (await repository.watchContacts(limit: 10).first).first;
      expect(contact.localId, localId);
      expect(contact.syncStatus, SyncStatus.pending);
      expect(contact.isLocalOnly, isTrue);
      expect(contact.remoteId, isNull);

      final item = (await queued(localId))!;
      expect(item.operation, SyncOperation.create);
      expect(item.revision, 0);
      expect(jsonDecode(item.payload), containsPair('firstName', 'Ava'));
      verify(() => syncEngine.flush()).called(1);
      verifyZeroInteractions(remote);
    });

    test('a newer contact goes above an older one', () async {
      await repository.createContact(ava);
      await repository.createContact(eva);

      expect(await visibleNames(), ['Eva', 'Ava']);
    });

    test('if queueing fails, the contact is not saved either', () async {
      await db.customStatement('DROP TABLE sync_queue');

      await expectLater(
        repository.createContact(ava),
        throwsA(isA<CacheFailure>()),
      );

      expect(await visibleNames(), isEmpty);
      verifyNever(() => syncEngine.flush());
    });
  });

  group('coalescing', () {
    const serverId = 'remote-1';

    setUp(
      () => db.contactsDao.upsertFromServer([
        const ContactDto(id: 1, firstName: 'Server', gender: 'female'),
      ]),
    );

    /// Makes the queued change look like it ran out of retries.
    Future<void> markFailed(String localId) async {
      await db.syncQueueDao.updateItem(
        (await queued(localId))!.copyWith(
          attempts: maxSyncAttempts,
          networkFailures: 3,
          nextAttemptAt: Value(DateTime(2100)),
          lastError: const Value('timeout'),
        ),
      );
      await db.contactsDao.updateFields(
        localId,
        const ContactsCompanion(syncStatus: Value(SyncStatus.failed)),
      );
    }

    /// Checks the queued item, and that it will be sent without delay.
    Future<void> expectQueued(
      String localId,
      SyncOperation operation, {
      required int revision,
      String? firstName,
    }) async {
      final item = (await queued(localId))!;
      expect(item.operation, operation);
      expect(item.revision, revision);
      final payload = jsonDecode(item.payload) as Map<String, dynamic>;
      expect(payload['firstName'], firstName);
      expect(item.attempts, 0);
      expect(item.networkFailures, 0);
      expect(item.nextAttemptAt, isNull);
      expect(item.lastError, isNull);
    }

    test('nothing + update = update', () async {
      await repository.updateContact(serverId, eva);

      await expectQueued(
        serverId,
        SyncOperation.update,
        revision: 0,
        firstName: 'Eva',
      );
      final contact = (await repository.getContact(serverId))!;
      expect(contact.firstName, 'Eva');
      expect(contact.gender, 'female', reason: 'not in the form, so kept');
      expect(contact.syncStatus, SyncStatus.pending);
    });

    test('nothing + delete = delete, and the contact is hidden', () async {
      await repository.deleteContact(serverId);

      await expectQueued(serverId, SyncOperation.delete, revision: 0);
      expect(await visibleNames(), isEmpty);
    });

    test('create + update = create with the new data', () async {
      final localId = await repository.createContact(ava);
      await markFailed(localId);

      await repository.updateContact(localId, eva);

      await expectQueued(
        localId,
        SyncOperation.create,
        revision: 1,
        firstName: 'Eva',
      );
      expect(await statusOf(localId), SyncStatus.pending);
    });

    test('create + delete = no item and no row', () async {
      final localId = await repository.createContact(ava);

      await repository.deleteContact(localId);

      expect(await queued(localId), isNull);
      final rows = await db.select(db.contacts).get();
      expect(rows.map((row) => row.localId), [serverId]);
    });

    test('update + update = update with the new data', () async {
      await repository.updateContact(serverId, ava);
      await markFailed(serverId);

      await repository.updateContact(serverId, eva);

      await expectQueued(
        serverId,
        SyncOperation.update,
        revision: 1,
        firstName: 'Eva',
      );
      expect(await statusOf(serverId), SyncStatus.pending);
    });

    test('update + delete = delete', () async {
      await repository.updateContact(serverId, ava);
      await markFailed(serverId);

      await repository.deleteContact(serverId);

      await expectQueued(serverId, SyncOperation.delete, revision: 1);
      expect(await repository.watchFailedCount().first, 0);
    });

    test('delete + anything is rejected', () async {
      await repository.deleteContact(serverId);

      await expectLater(
        repository.updateContact(serverId, ava),
        throwsA(isA<NotFoundFailure>()),
      );
      await expectLater(
        repository.deleteContact(serverId),
        throwsA(isA<NotFoundFailure>()),
      );
      await expectQueued(serverId, SyncOperation.delete, revision: 0);
    });
  });

  test('watchPendingChanges counts changes that have not failed', () async {
    final first = await repository.createContact(ava);
    await repository.createContact(eva);
    expect(await repository.watchPendingChanges().first, (
      count: 2,
      isConnectionDown: false,
    ));

    final item = (await queued(first))!;
    await db.syncQueueDao.updateItem(item.copyWith(networkFailures: 1));
    expect(await repository.watchPendingChanges().first, (
      count: 2,
      isConnectionDown: true,
    ));

    await db.syncQueueDao.updateItem(item.copyWith(attempts: maxSyncAttempts));
    expect(await repository.watchPendingChanges().first, (
      count: 1,
      isConnectionDown: false,
    ));
  });

  test('retryFailed is passed on to the sync engine', () async {
    when(() => syncEngine.retryFailed()).thenAnswer((_) async {});

    await repository.retryFailed();

    verify(() => syncEngine.retryFailed()).called(1);
  });

  test('watchContact follows one contact until it is deleted', () async {
    final localId = await repository.createContact(ava);
    final names = repository.watchContact(localId).map((c) => c?.firstName);
    expect(await names.first, 'Ava');

    await repository.deleteContact(localId);

    final contact = await repository.watchContact(localId).first;
    expect(contact, isNull);
  });
}
