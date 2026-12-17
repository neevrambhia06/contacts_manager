import 'package:drift/drift.dart';

import 'app_database.dart';
import 'tables.dart';

part 'sync_queue_dao.g.dart';

/// After this many attempts an item counts as failed: it is no longer retried
/// automatically and waits for the user. Not reaching the server at all does
/// not count as an attempt.
const maxSyncAttempts = 5;

@DriftAccessor(tables: [SyncQueue])
class SyncQueueDao extends DatabaseAccessor<AppDatabase>
    with _$SyncQueueDaoMixin {
  SyncQueueDao(super.attachedDatabase);

  Future<int> enqueue(SyncQueueCompanion item) => into(syncQueue).insert(item);

  /// The contact's queued change, even if it failed or waits for a retry.
  Future<SyncQueueItem?> pendingFor(String contactLocalId) => (select(
    syncQueue,
  )..where((q) => q.contactLocalId.equals(contactLocalId))).getSingleOrNull();

  /// Items to send now, oldest first. Leaves out failed items and those still
  /// waiting for their retry time.
  ///
  /// Items that could not be sent go behind the others. Otherwise one that
  /// always times out would be first every time, and block the rest.
  Future<List<SyncQueueItem>> dueItems(DateTime now) =>
      (select(syncQueue)
            ..where(
              (q) =>
                  q.attempts.isSmallerThanValue(maxSyncAttempts) &
                  (q.nextAttemptAt.isNull() |
                      q.nextAttemptAt.isSmallerOrEqualValue(now)),
            )
            ..orderBy([
              (q) => OrderingTerm.asc(q.networkFailures),
              (q) => OrderingTerm.asc(q.id),
            ]))
          .get();

  /// Every item that has not failed, due or not.
  Stream<List<SyncQueueItem>> watchPending() => (select(
    syncQueue,
  )..where((q) => q.attempts.isSmallerThanValue(maxSyncAttempts))).watch();

  /// The earliest retry still to come, or null if nothing waits for one.
  Future<DateTime?> nextRetryAt(DateTime now) async {
    final earliest = syncQueue.nextAttemptAt.min();
    final row =
        await (selectOnly(syncQueue)
              ..addColumns([earliest])
              ..where(
                syncQueue.attempts.isSmallerThanValue(maxSyncAttempts) &
                    syncQueue.nextAttemptAt.isBiggerThanValue(now),
              ))
            .getSingle();
    return row.read(earliest);
  }

  /// Makes items due that only wait because the server could not be reached.
  Future<void> skipNetworkBackoff() =>
      (update(syncQueue)..where((q) => q.networkFailures.isBiggerThanValue(0)))
          .write(const SyncQueueCompanion(nextAttemptAt: Value(null)));

  /// Makes failed items due again, as if they had never been tried.
  Future<void> resetFailedItems() =>
      (update(
        syncQueue,
      )..where((q) => q.attempts.isBiggerOrEqualValue(maxSyncAttempts))).write(
        const SyncQueueCompanion(
          attempts: Value(0),
          nextAttemptAt: Value(null),
        ),
      );

  // Not called update and delete, as drift's base class uses those names.
  Future<void> updateItem(SyncQueueItem item) =>
      update(syncQueue).replace(item);

  Future<void> deleteItem(int id) =>
      (delete(syncQueue)..where((q) => q.id.equals(id))).go();
}
