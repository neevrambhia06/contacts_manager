import 'package:drift/drift.dart';

import 'app_database.dart';
import 'tables.dart';

part 'sync_queue_dao.g.dart';

/// After this many attempts an item counts as failed: it is no longer retried
/// automatically and waits for the user.
const maxSyncAttempts = 5;

@DriftAccessor(tables: [SyncQueue])
class SyncQueueDao extends DatabaseAccessor<AppDatabase>
    with _$SyncQueueDaoMixin {
  SyncQueueDao(super.attachedDatabase);

  Future<int> enqueue(SyncQueueCompanion item) => into(syncQueue).insert(item);

  /// Every queued change for one contact, oldest first.
  Future<List<SyncQueueItem>> pendingFor(String contactLocalId) =>
      (select(syncQueue)
            ..where((q) => q.contactLocalId.equals(contactLocalId))
            ..orderBy([(q) => OrderingTerm.asc(q.id)]))
          .get();

  /// Items to send now, oldest first. Leaves out failed items and those still
  /// waiting for their retry time.
  Future<List<SyncQueueItem>> dueItems(DateTime now) =>
      (select(syncQueue)
            ..where(
              (q) =>
                  q.attempts.isSmallerThanValue(maxSyncAttempts) &
                  (q.nextAttemptAt.isNull() |
                      q.nextAttemptAt.isSmallerOrEqualValue(now)),
            )
            ..orderBy([(q) => OrderingTerm.asc(q.id)]))
          .get();

  // Not called update and delete, as drift's base class uses those names.
  Future<void> updateItem(SyncQueueItem item) =>
      update(syncQueue).replace(item);

  Future<void> deleteItem(int id) =>
      (delete(syncQueue)..where((q) => q.id.equals(id))).go();

  Stream<int> watchFailedCount() {
    final count = syncQueue.id.count();
    final query = selectOnly(syncQueue)
      ..addColumns([count])
      ..where(syncQueue.attempts.isBiggerOrEqualValue(maxSyncAttempts));
    return query.map((row) => row.read(count)!).watchSingle();
  }
}
