import 'dart:async';

import 'package:contacts_manager/core/error/exceptions.dart';
import 'package:contacts_manager/core/network/connectivity_service.dart';
import 'package:contacts_manager/features/contacts/data/datasources/local/app_database.dart';
import 'package:contacts_manager/features/contacts/data/datasources/local/sync_queue_dao.dart';
import 'package:contacts_manager/features/contacts/data/datasources/remote/contacts_remote_data_source.dart';
import 'package:contacts_manager/features/contacts/data/models/contact_draft_json.dart';
import 'package:contacts_manager/features/contacts/data/models/contact_dto.dart';
import 'package:contacts_manager/features/contacts/data/repositories/contacts_repository_impl.dart';
import 'package:contacts_manager/features/contacts/data/sync/backoff_calculator.dart';
import 'package:contacts_manager/features/contacts/data/sync/sync_engine.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact_draft.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements ContactsRemoteDataSource {}

class MockConnectivity extends Mock implements ConnectivityService {}

class MockSyncEngine extends Mock implements SyncEngine {}

class MockBackoff extends Mock implements BackoffCalculator {}

void main() {
  late AppDatabase db;
  late MockRemote remote;
  late MockConnectivity connectivity;
  late MockBackoff backoff;
  late ContactsRepositoryImpl repository;
  late SyncEngine engine;
  late DateTime clock;

  const ava = ContactDraft(firstName: 'Ava', city: 'Pune', company: 'Acme');
  const eva = ContactDraft(firstName: 'Eva');
  const serverPageOne = [
    ContactDto(id: 1, firstName: 'One'),
    ContactDto(id: 2, firstName: 'Two'),
  ];

  setUpAll(() => registerFallbackValue(ava));

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    remote = MockRemote();
    connectivity = MockConnectivity();
    backoff = MockBackoff();
    clock = DateTime(2026, 1, 1, 12);

    when(() => connectivity.isOnline).thenAnswer((_) async => true);
    when(() => backoff.delayFor(any())).thenReturn(const Duration(seconds: 2));
    when(() => remote.create(any())).thenAnswer((_) async => 209);
    when(() => remote.update(any(), any())).thenAnswer((_) async {});
    when(() => remote.delete(any())).thenAnswer((_) async {});
    when(() => remote.fetchPage(limit: 20, skip: 0))
        .thenAnswer((_) async => (contacts: serverPageOne, total: 2));

    // The real repository makes the changes, but with a mock engine, so that
    // nothing is sent until a test calls engine.flush().
    final idleEngine = MockSyncEngine();
    when(() => idleEngine.flush()).thenAnswer((_) async {});
    repository = ContactsRepositoryImpl(db, remote, connectivity, idleEngine);

    engine = SyncEngine(db, remote, connectivity, backoff, now: () => clock);
    await db.contactsDao.upsertFromServer(serverPageOne);
  });

  tearDown(() async {
    engine.dispose();
    await db.close();
  });

  Future<SyncQueueItem?> queued(String localId) =>
      db.syncQueueDao.pendingFor(localId);

  Future<SyncStatus?> statusOf(String localId) async =>
      (await repository.getContact(localId))?.syncStatus;

  Future<List<String>> allRowIds() async => [
    for (final row in await db.select(db.contacts).get()) row.localId,
  ];

  /// Makes `remote.create` wait until the returned completer is completed.
  Completer<int> holdCreate() {
    final response = Completer<int>();
    when(() => remote.create(any())).thenAnswer((_) => response.future);
    return response;
  }

  group('success', () {
    test('create: sent once, then synced, and the id is ignored', () async {
      final localId = await repository.createContact(ava);

      await engine.flush();

      verify(() => remote.create(ava)).called(1);
      expect(await queued(localId), isNull);
      final contact = (await repository.getContact(localId))!;
      expect(contact.syncStatus, SyncStatus.synced);
      expect(contact.remoteId, isNull);
    });

    test('two creates can both sync, though both get the same id', () async {
      final first = await repository.createContact(ava);
      final second = await repository.createContact(eva);

      await engine.flush();

      verifyInOrder([() => remote.create(ava), () => remote.create(eva)]);
      expect(await statusOf(first), SyncStatus.synced);
      expect(await statusOf(second), SyncStatus.synced);
    });

    test('update and delete of a local-only contact are not sent', () async {
      final localId = await repository.createContact(ava);
      await engine.flush();
      clearInteractions(remote);

      await repository.updateContact(localId, eva);
      await engine.flush();
      expect(await queued(localId), isNull);
      expect(await statusOf(localId), SyncStatus.synced);

      await repository.deleteContact(localId);
      await engine.flush();
      expect(await queued(localId), isNull);
      expect(await allRowIds(), isNot(contains(localId)));

      verifyNever(() => remote.create(any()));
      verifyNever(() => remote.update(any(), any()));
      verifyNever(() => remote.delete(any()));
    });

    test('a synced edit of a server contact survives a refresh', () async {
      await repository.updateContact('remote-1', ava);
      await engine.flush();
      verify(() => remote.update(1, ava)).called(1);
      expect(await statusOf('remote-1'), SyncStatus.synced);

      await repository.refresh();

      expect((await repository.getContact('remote-1'))?.firstName, 'Ava');
    });

    test('a synced delete of a server contact survives a refresh', () async {
      await repository.deleteContact('remote-1');
      await engine.flush();
      verify(() => remote.delete(1)).called(1);
      expect(await queued('remote-1'), isNull);

      await repository.refresh();

      final visible = await repository.watchContacts(limit: 10).first;
      expect(visible.map((c) => c.localId), ['remote-2']);
      expect(await allRowIds(), contains('remote-1'));
    });
  });

  group('failure', () {
    for (final error in const [
      RequestTimeoutException(),
      NoConnectionException(),
    ]) {
      test('$error: waits for the backoff and stops the flush', () async {
        when(() => remote.create(any())).thenAnswer((_) async => throw error);
        final first = await repository.createContact(ava);
        final second = await repository.createContact(eva);

        await engine.flush();

        verify(() => remote.create(ava)).called(1);
        verifyNever(() => remote.create(eva));
        final item = (await queued(first))!;
        expect(item.networkFailures, 1);
        expect(item.attempts, 0);
        expect(item.nextAttemptAt, clock.add(const Duration(seconds: 2)));
        expect(item.lastError, '$error');
        expect(await statusOf(first), SyncStatus.pending);
        expect((await queued(second))!.networkFailures, 0);

        // Not sent again before its time has come.
        when(() => remote.create(any())).thenAnswer((_) async => 209);
        clock = clock.add(const Duration(seconds: 1));
        await engine.flush();
        expect(await queued(first), isNotNull);

        clock = clock.add(const Duration(seconds: 1));
        await engine.flush();
        expect(await queued(first), isNull);
      });
    }

    test(
      'a long time without connection never marks a change failed',
      () async {
        when(() => remote.create(any()))
            .thenAnswer((_) async => throw const NoConnectionException());
        final localId = await repository.createContact(ava);

        for (var i = 0; i < 20; i++) {
          await engine.flush();
          clock = clock.add(const Duration(minutes: 10));
        }

        expect(await statusOf(localId), SyncStatus.pending);
        final item = (await queued(localId))!;
        expect(item.attempts, 0);
        expect(item.networkFailures, 20);
        // The wait grows with the number of connection problems.
        verify(() => backoff.delayFor(19)).called(1);
      },
    );

    test('connection problems do not use up server attempts', () async {
      final errors = [
        const ServerException(500),
        const NoConnectionException(),
        const NoConnectionException(),
        const ServerException(500),
      ];
      when(() => remote.create(any()))
          .thenAnswer((_) async => throw errors.removeAt(0));
      final localId = await repository.createContact(ava);

      while (errors.isNotEmpty) {
        await engine.flush();
        clock = clock.add(const Duration(minutes: 10));
      }

      final item = (await queued(localId))!;
      expect(item.attempts, 2);
      expect(item.networkFailures, 0, reason: 'the server was reached again');
    });

    for (final status in [408, 429]) {
      test('$status: retried later, like a 500', () async {
        when(() => remote.create(ava))
            .thenAnswer((_) async => throw ClientException(status));
        final first = await repository.createContact(ava);
        final second = await repository.createContact(eva);

        await engine.flush();

        expect((await queued(first))!.attempts, 1);
        expect(await statusOf(first), SyncStatus.pending);
        expect(await statusOf(second), SyncStatus.synced);
      });
    }

    test('Retry-After is the minimum wait', () async {
      Future<Duration> waitAfter(Duration retryAfter) async {
        when(() => remote.create(any())).thenAnswer(
          (_) async => throw ClientException(429, retryAfter: retryAfter),
        );
        final localId = await repository.createContact(ava);
        await engine.flush();
        return (await queued(localId))!.nextAttemptAt!.difference(clock);
      }

      expect(
        await waitAfter(const Duration(seconds: 60)),
        const Duration(seconds: 60),
      );
      // Shorter than the backoff, so the backoff is used.
      expect(
        await waitAfter(const Duration(seconds: 1)),
        const Duration(seconds: 2),
      );
    });

    test('500: waits for the backoff but goes on with the next item', () async {
      when(() => remote.create(ava))
          .thenAnswer((_) async => throw const ServerException(500));
      final first = await repository.createContact(ava);
      final second = await repository.createContact(eva);

      await engine.flush();

      expect((await queued(first))!.attempts, 1);
      expect(await statusOf(second), SyncStatus.synced);
    });

    test('after 5 failures it is marked failed, and retryFailed syncs '
        'it', () async {
      when(() => remote.create(any()))
          .thenAnswer((_) async => throw const ServerException(500));
      final localId = await repository.createContact(ava);

      for (var i = 1; i <= maxSyncAttempts; i++) {
        expect(await statusOf(localId), SyncStatus.pending);
        await engine.flush();
        expect((await queued(localId))!.attempts, i);
        clock = clock.add(const Duration(minutes: 10));
      }
      expect(await statusOf(localId), SyncStatus.failed);
      expect(await repository.watchFailedCount().first, 1);

      // No longer retried automatically.
      clearInteractions(remote);
      await engine.flush();
      verifyNever(() => remote.create(any()));

      when(() => remote.create(any())).thenAnswer((_) async => 209);
      await engine.retryFailed();

      verify(() => remote.create(ava)).called(1);
      expect(await statusOf(localId), SyncStatus.synced);
      expect(await repository.watchFailedCount().first, 0);
    });

    test('400: marked failed at once, and the next item is sent', () async {
      when(() => remote.create(ava))
          .thenAnswer((_) async => throw const ClientException(400));
      final first = await repository.createContact(ava);
      final second = await repository.createContact(eva);

      await engine.flush();

      expect(await statusOf(first), SyncStatus.failed);
      expect((await queued(first))!.attempts, maxSyncAttempts);
      expect((await queued(first))!.lastError, 'ClientException(400)');
      expect(await statusOf(second), SyncStatus.synced);
    });

    test('404 on a server contact counts as success', () async {
      when(() => remote.delete(1))
          .thenAnswer((_) async => throw const NotFoundException());
      when(() => remote.update(2, any()))
          .thenAnswer((_) async => throw const NotFoundException());
      await repository.deleteContact('remote-1');
      await repository.updateContact('remote-2', ava);

      await engine.flush();

      expect(await queued('remote-1'), isNull);
      expect(await queued('remote-2'), isNull);
      expect(await statusOf('remote-2'), SyncStatus.synced);
      expect(await repository.watchFailedCount().first, 0);
    });

    test('offline: sends nothing and uses up no attempts', () async {
      when(() => connectivity.isOnline).thenAnswer((_) async => false);
      final localId = await repository.createContact(ava);

      await engine.flush();

      verifyNever(() => remote.create(any()));
      expect((await queued(localId))!.attempts, 0);
    });
  });

  group('changes while a request is in flight', () {
    test('create, then edit: the edit stays queued as an update', () async {
      final response = holdCreate();
      final localId = await repository.createContact(ava);
      final flushing = engine.flush();
      await untilCalled(() => remote.create(any()));

      await repository.updateContact(localId, eva);
      // Stops the engine after this request, to look at what it left behind.
      engine.dispose();
      response.complete(209);
      await flushing;

      final item = (await queued(localId))!;
      expect(item.operation, SyncOperation.update);
      expect(draftFromPayload(item.payload), eva);
      expect(item.attempts, 0);
      expect(await statusOf(localId), SyncStatus.pending);
    });

    test('create, then edit: the same flush then completes the edit', () async {
      final response = holdCreate();
      final localId = await repository.createContact(ava);
      final flushing = engine.flush();
      await untilCalled(() => remote.create(any()));

      await repository.updateContact(localId, eva);
      response.complete(209);
      await flushing;

      verify(() => remote.create(any())).called(1);
      expect(await queued(localId), isNull);
      final contact = (await repository.getContact(localId))!;
      expect(contact.firstName, 'Eva');
      expect(contact.syncStatus, SyncStatus.synced);
    });

    test('server update, then edit: the new data is sent as well', () async {
      final response = Completer<void>();
      when(() => remote.update(1, ava)).thenAnswer((_) => response.future);
      await repository.updateContact('remote-1', ava);
      final flushing = engine.flush();
      await untilCalled(() => remote.update(1, ava));

      await repository.updateContact('remote-1', eva);
      response.complete();
      await flushing;

      verifyInOrder([() => remote.update(1, ava), () => remote.update(1, eva)]);
      expect(await statusOf('remote-1'), SyncStatus.synced);
    });

    test(
      'edit while the old data is being rejected: the edit is sent',
      () async {
        final response = holdCreate();
        final localId = await repository.createContact(ava);
        final flushing = engine.flush();
        await untilCalled(() => remote.create(ava));

        await repository.updateContact(localId, eva);
        when(() => remote.create(eva)).thenAnswer((_) async => 209);
        response.completeError(const ClientException(400));
        await flushing;

        verify(() => remote.create(eva)).called(1);
        expect(await statusOf(localId), SyncStatus.synced);
      },
    );

    test('create, then delete: a late success brings nothing back', () async {
      final response = holdCreate();
      final localId = await repository.createContact(ava);
      final flushing = engine.flush();
      await untilCalled(() => remote.create(any()));

      await repository.deleteContact(localId);
      response.complete(209);
      await flushing;

      expect(await queued(localId), isNull);
      expect(await allRowIds(), isNot(contains(localId)));
    });

    test('create, then delete: a late failure brings nothing back', () async {
      final response = holdCreate();
      final localId = await repository.createContact(ava);
      final flushing = engine.flush();
      await untilCalled(() => remote.create(any()));

      await repository.deleteContact(localId);
      response.completeError(const ServerException(500));
      await flushing;

      expect(await queued(localId), isNull);
      expect(await allRowIds(), isNot(contains(localId)));
    });

    test('create deleted just before it is sent does not stop the rest', () async {
      final first = await repository.createContact(ava);
      final second = await repository.createContact(eva);
      // The engine calls this after reading the first item and before sending.
      when(() => remote.create(ava)).thenAnswer((_) async {
        await repository.deleteContact(first);
        return 209;
      });

      await engine.flush();

      expect(await allRowIds(), isNot(contains(first)));
      expect(await statusOf(second), SyncStatus.synced);
    });

    test('flush called twice at once sends each item once', () async {
      await repository.createContact(ava);
      await repository.createContact(eva);

      await Future.wait([engine.flush(), engine.flush()]);

      verify(() => remote.create(ava)).called(1);
      verify(() => remote.create(eva)).called(1);
    });
  });

  group('triggers', () {
    late StreamController<bool> onlineChanges;

    setUp(() {
      onlineChanges = StreamController<bool>();
      when(() => connectivity.onStatusChange)
          .thenAnswer((_) => onlineChanges.stream);
      // These tests wait for real timers, so they need the real time.
      engine = SyncEngine(db, remote, connectivity, backoff);
    });
    tearDown(() => onlineChanges.close());

    Future<void> untilQueueIsEmpty() =>
        expectLater(db.select(db.syncQueue).watch(), emitsThrough(isEmpty));

    test('starting sends what was left in the queue', () async {
      await repository.createContact(ava);

      engine.start();

      await untilQueueIsEmpty();
      verify(() => remote.create(ava)).called(1);
    });

    test('coming back online sends the queue', () async {
      when(() => connectivity.isOnline).thenAnswer((_) async => false);
      await repository.createContact(ava);
      engine.start();
      await engine.flush();
      verifyNever(() => remote.create(any()));

      when(() => connectivity.isOnline).thenAnswer((_) async => true);
      onlineChanges.add(true);

      await untilQueueIsEmpty();
    });

    test('coming back online does not wait for the rest of a network '
        'backoff', () async {
      when(() => connectivity.isOnline).thenAnswer((_) async => false);
      final localId = await repository.createContact(ava);
      engine.start();
      await engine.flush();
      await db.syncQueueDao.updateItem(
        (await queued(localId))!.copyWith(
          networkFailures: 8,
          nextAttemptAt: Value(DateTime.now().add(const Duration(minutes: 5))),
        ),
      );

      when(() => connectivity.isOnline).thenAnswer((_) async => true);
      onlineChanges.add(true);

      await untilQueueIsEmpty();
    });

    test('an item that failed is retried by the timer', () async {
      // At least a second, because the database stores whole seconds.
      when(() => backoff.delayFor(any()))
          .thenReturn(const Duration(seconds: 1));
      var calls = 0;
      when(() => remote.create(any())).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const ServerException(500);
        return 209;
      });
      await repository.createContact(ava);

      engine.start();

      await untilQueueIsEmpty();
      expect(calls, 2);
    });

    test('an item that always times out does not block the others', () async {
      when(() => backoff.delayFor(any()))
          .thenReturn(const Duration(milliseconds: 50));
      when(() => remote.create(ava))
          .thenAnswer((_) async => throw const RequestTimeoutException());
      final first = await repository.createContact(ava);
      final second = await repository.createContact(eva);

      engine.start();

      await expectLater(
        repository.watchContact(second).map((c) => c?.syncStatus),
        emitsThrough(SyncStatus.synced),
      );
      expect(await statusOf(first), SyncStatus.pending);
    });
  });
}
