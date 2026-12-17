import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../domain/entities/sync_status.dart';
import '../datasources/local/app_database.dart';
import '../datasources/local/sync_queue_dao.dart';
import '../datasources/remote/contacts_remote_data_source.dart';
import '../models/contact_draft_json.dart';
import 'backoff_calculator.dart';

/// Sends queued changes to the server, one at a time and oldest first.
///
/// An item leaves the queue only after it succeeded. If the connection drops
/// halfway, the item is still there and is sent again.
class SyncEngine {
  SyncEngine(
    this._db,
    this._remote,
    this._connectivity,
    this._backoff, {
    this._now = DateTime.now,
  });

  final AppDatabase _db;
  final ContactsRemoteDataSource _remote;
  final ConnectivityService _connectivity;
  final BackoffCalculator _backoff;
  final DateTime Function() _now;

  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _retryTimer;
  bool _isFlushing = false;
  bool _flushAgain = false;
  bool _isDisposed = false;

  /// Sends what is left from last time, and again whenever we come online.
  void start() {
    _connectivitySubscription = _connectivity.onStatusChange
        .where((isOnline) => isOnline)
        .listen((_) => _flushNow());
    unawaited(_flushNow());
  }

  /// The connection may be back, so do not wait for the rest of a backoff that
  /// was about having no connection.
  Future<void> _flushNow() async {
    await _db.syncQueueDao.skipNetworkBackoff();
    await flush();
  }

  void dispose() {
    _isDisposed = true;
    _retryTimer?.cancel();
    _connectivitySubscription?.cancel();
  }

  /// Sends every change that is due. Does nothing when offline.
  Future<void> flush() async {
    if (_isFlushing) {
      // The running flush may have just seen an empty queue, so without this a
      // change saved at that moment would wait for the next trigger.
      _flushAgain = true;
      return;
    }
    _isFlushing = true;
    try {
      do {
        _flushAgain = false;
        final resumeAt = await _sendDueItems();
        await _scheduleRetry(resumeAt);
      } while (_flushAgain && !_isDisposed);
    } finally {
      _isFlushing = false;
    }
  }

  /// Puts every failed change back in the queue and tries again.
  Future<void> retryFailed() async {
    await _db.transaction(() async {
      await _db.syncQueueDao.resetFailedItems();
      await _db.contactsDao.markFailedAsPending();
    });
    await flush();
  }

  /// Returns when to continue if the connection seems to be down, or null if
  /// the queue was worked through.
  Future<DateTime?> _sendDueItems() async {
    if (!await _connectivity.isOnline) return null;

    while (!_isDisposed) {
      // Read again for every item, because the user may have edited or deleted
      // a contact while the previous item was being sent.
      final dueItems = await _db.syncQueueDao.dueItems(_now());
      if (dueItems.isEmpty) return null;
      final item = dueItems.first;

      try {
        await _send(item);
      } on RemoteException catch (error) {
        final retryAt = _retryTime(item, error);
        await _saveFailure(item, error, retryAt);
        // We are probably offline, so the other items would fail as well.
        if (_isConnectionProblem(error)) return retryAt;
        continue;
      }
      await _saveSuccess(item);
    }
    return null;
  }

  Future<void> _send(SyncQueueItem item) async {
    // Does not read the contact's row: if the user just deleted the contact,
    // there is none.
    if (item.operation == SyncOperation.create) {
      // The returned id is ignored: it is the same for every new contact, and
      // the server does not store the contact.
      await _remote.create(draftFromPayload(item.payload));
      return;
    }

    final contact = await _db.contactsDao.getRowEvenIfDeleted(
      item.contactLocalId,
    );
    // The server never stored this contact, so there is nothing to change.
    if (contact.isLocalOnly) return;

    try {
      if (item.operation == SyncOperation.update) {
        await _remote.update(contact.remoteId!, draftFromPayload(item.payload));
      } else {
        await _remote.delete(contact.remoteId!);
      }
    } on NotFoundException {
      // Already gone on the server. For a delete that is what we wanted, and
      // an update will never succeed, so retrying is pointless either way.
    }
  }

  Future<void> _saveSuccess(SyncQueueItem sent) {
    return _db.transaction(() async {
      final current = await _db.syncQueueDao.pendingFor(sent.contactLocalId);

      // Created and then deleted while the create was being sent. The row is
      // gone too, and must not come back.
      if (current == null) return;

      if (current.revision != sent.revision) {
        // Edited or deleted while sending, so the latest data is still unsent.
        await _db.syncQueueDao.updateItem(
          current.copyWith(
            operation: current.operation == SyncOperation.create
                ? SyncOperation.update
                : current.operation,
            attempts: 0,
            networkFailures: 0,
            nextAttemptAt: const Value(null),
            lastError: const Value(null),
          ),
        );
        return;
      }

      await _db.syncQueueDao.deleteItem(current.id);
      final contact = await _db.contactsDao.getRowEvenIfDeleted(
        current.contactLocalId,
      );
      if (contact.isDeleted && contact.isLocalOnly) {
        await _db.contactsDao.hardDelete(contact.localId);
      } else {
        // Deleted server contacts stay as hidden rows, see [Contacts].
        await _db.contactsDao.updateFields(
          contact.localId,
          const ContactsCompanion(syncStatus: Value(SyncStatus.synced)),
        );
      }
    });
  }

  bool _isConnectionProblem(RemoteException error) =>
      error is NoConnectionException || error is RequestTimeoutException;

  DateTime _retryTime(SyncQueueItem item, RemoteException error) {
    final delay = _backoff.delayFor(
      _isConnectionProblem(error) ? item.networkFailures : item.attempts,
    );
    final minimum = error is ClientException ? error.retryAfter : null;
    return _now().add(minimum != null && minimum > delay ? minimum : delay);
  }

  Future<void> _saveFailure(
    SyncQueueItem sent,
    RemoteException error,
    DateTime retryAt,
  ) {
    return _db.transaction(() async {
      final current = await _db.syncQueueDao.pendingFor(sent.contactLocalId);
      if (current == null) return; // Deleted meanwhile, as in _saveSuccess.

      // Does not use up an attempt, so a long time offline never makes a
      // change fail.
      if (_isConnectionProblem(error)) {
        await _db.syncQueueDao.updateItem(
          current.copyWith(
            networkFailures: current.networkFailures + 1,
            nextAttemptAt: Value(retryAt),
            lastError: Value('$error'),
          ),
        );
        return;
      }

      // The server refused the data itself, so it would refuse it again.
      final isPermanent =
          error is NotFoundException ||
          (error is ClientException && !error.isRetryable);

      // But the user changed that data while it was being sent. The new data
      // has not been refused, so leave it queued.
      if (isPermanent && current.revision != sent.revision) return;

      final attempts = isPermanent ? maxSyncAttempts : current.attempts + 1;
      await _db.syncQueueDao.updateItem(
        current.copyWith(
          attempts: attempts,
          networkFailures: 0,
          nextAttemptAt: Value(retryAt),
          lastError: Value('$error'),
        ),
      );
      if (attempts >= maxSyncAttempts) {
        await _db.contactsDao.updateFields(
          current.contactLocalId,
          const ContactsCompanion(syncStatus: Value(SyncStatus.failed)),
        );
      }
    });
  }

  /// Keeps one timer, for the earliest retry.
  Future<void> _scheduleRetry(DateTime? resumeAt) async {
    // After a connection problem, items that were not tried yet have no retry
    // time of their own, so [resumeAt] makes sure they are not forgotten.
    final retryAt = resumeAt ?? await _db.syncQueueDao.nextRetryAt(_now());
    _retryTimer?.cancel();
    if (retryAt == null || _isDisposed) return;
    _retryTimer = Timer(retryAt.difference(_now()), flush);
  }
}

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final engine = SyncEngine(
    ref.watch(appDatabaseProvider),
    ref.watch(contactsRemoteDataSourceProvider),
    ref.watch(connectivityServiceProvider),
    BackoffCalculator(),
  );
  ref.onDispose(engine.dispose);
  return engine;
});
