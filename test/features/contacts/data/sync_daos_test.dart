import 'package:contacts_manager/features/contacts/data/datasources/local/app_database.dart';
import 'package:contacts_manager/features/contacts/data/datasources/local/sync_meta_dao.dart';
import 'package:contacts_manager/features/contacts/data/datasources/local/sync_queue_dao.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 1, 1, 12);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('SyncQueueDao', () {
    late SyncQueueDao dao;
    setUp(() => dao = db.syncQueueDao);

    Future<int> enqueue(
      String contactLocalId, {
      int attempts = 0,
      DateTime? nextAttemptAt,
    }) => dao.enqueue(
      SyncQueueCompanion.insert(
        contactLocalId: contactLocalId,
        operation: SyncOperation.update,
        payload: '{}',
        attempts: Value(attempts),
        nextAttemptAt: Value(nextAttemptAt),
        createdAt: now,
      ),
    );

    test('dueItems returns sendable items, oldest first', () async {
      final first = await enqueue('a');
      await enqueue('b', nextAttemptAt: now.add(const Duration(seconds: 5)));
      final retryNow = await enqueue('c', attempts: 1, nextAttemptAt: now);
      await enqueue('d', attempts: maxSyncAttempts);
      final last = await enqueue('e');

      final due = await dao.dueItems(now);

      expect(due.map((item) => item.id), [first, retryNow, last]);
    });

    test(
      'pendingFor finds an item even while it waits or has failed',
      () async {
        final waiting = await enqueue(
          'a',
          nextAttemptAt: now.add(const Duration(hours: 1)),
        );
        final failed = await enqueue('b', attempts: maxSyncAttempts);

        expect((await dao.pendingFor('a'))?.id, waiting);
        expect((await dao.pendingFor('b'))?.id, failed);
        expect(await dao.pendingFor('c'), isNull);
      },
    );

    test('a contact cannot have two items', () async {
      await enqueue('a');

      await expectLater(enqueue('a'), throwsA(isA<SqliteException>()));
      expect((await dao.pendingFor('a'))?.revision, 0);
    });

    test('updateItem and deleteItem change only that item', () async {
      final a = await enqueue('a');
      final b = await enqueue('b');

      final item = (await dao.pendingFor('a'))!;
      await dao.updateItem(
        item.copyWith(attempts: 2, lastError: const Value('timeout')),
      );
      await dao.deleteItem(b);

      final left = await dao.dueItems(now);
      expect(left.single.id, a);
      expect(left.single.attempts, 2);
      expect(left.single.lastError, 'timeout');
    });

    test('watchFailedCount counts items that ran out of attempts', () async {
      await enqueue('a', attempts: maxSyncAttempts - 1);
      expect(await dao.watchFailedCount().first, 0);

      await enqueue('b', attempts: maxSyncAttempts);
      expect(await dao.watchFailedCount().first, 1);
    });
  });

  test(
    'SyncMetaDao reads back what was set, and the latest value wins',
    () async {
      final dao = db.syncMetaDao;
      expect(await dao.get(SyncMetaKey.nextSkip), isNull);

      await dao.set(SyncMetaKey.nextSkip, 20);
      await dao.set(SyncMetaKey.nextSkip, 40);
      await dao.set(SyncMetaKey.lastRefreshedAt, now);

      expect(await dao.get(SyncMetaKey.nextSkip), 40);
      expect(await dao.get(SyncMetaKey.lastRefreshedAt), now);
      expect(await dao.get(SyncMetaKey.total), isNull);
    },
  );
}
