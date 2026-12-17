import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/contact_draft.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/repositories/contacts_repository.dart';
import '../datasources/local/app_database.dart';
import '../datasources/local/sync_meta_dao.dart';
import '../datasources/remote/contacts_remote_data_source.dart';
import '../models/contact_draft_json.dart';
import '../models/contact_mappers.dart';
import '../sync/sync_engine.dart';

class ContactsRepositoryImpl implements ContactsRepository {
  ContactsRepositoryImpl(
    this._db,
    this._remote,
    this._connectivity,
    this._syncEngine,
  );

  static const _pageSize = 20;

  final AppDatabase _db;
  final ContactsRemoteDataSource _remote;
  final ConnectivityService _connectivity;
  final SyncEngine _syncEngine;

  Future<bool>? _runningLoad;
  CancelToken? _searchToken;

  // ---- Reads: always from the local database ----

  @override
  Stream<List<Contact>> watchContacts({required int limit}) =>
      _db.contactsDao.watchContacts(limit).map(_toEntities);

  @override
  Stream<List<Contact>> watchSearch(String query) =>
      _db.contactsDao.watchSearch(query).map(_toEntities);

  @override
  Stream<Contact?> watchContact(String localId) =>
      _db.contactsDao.watchContact(localId).map((row) => row?.toEntity());

  @override
  Future<Contact?> getContact(String localId) => _guard(
    () async => (await _db.contactsDao.getContact(localId))?.toEntity(),
  );

  @override
  Stream<int> watchFailedCount() => _db.contactsDao.watchFailedCount();

  @override
  Stream<PendingChanges> watchPendingChanges() =>
      _db.syncQueueDao.watchPending().map(
        (items) => (
          count: items.length,
          isConnectionDown: items.any((item) => item.networkFailures > 0),
        ),
      );

  // ---- Fetching: saves to the database, which updates the streams above ----

  @override
  Future<bool> loadNextPage() =>
      // Scrolling can ask for the same page many times, so share one request.
      _runningLoad ??= _guard(_loadNextPage)
          .whenComplete(() => _runningLoad = null);

  Future<bool> _loadNextPage() async {
    final nextSkip = await _db.syncMetaDao.get(SyncMetaKey.nextSkip) ?? 0;
    final total = await _db.syncMetaDao.get(SyncMetaKey.total);
    if (total != null && nextSkip >= total) return false;
    return _fetchPage(skip: nextSkip);
  }

  @override
  Future<void> refresh() async {
    // Fail at once, so pull-to-refresh does not spin until a timeout.
    if (!await _connectivity.isOnline) throw const NetworkFailure();
    await _guard(() => _fetchPage(skip: 0));
  }

  /// Returns whether there are more pages to load.
  Future<bool> _fetchPage({required int skip}) async {
    final page = await _remote.fetchPage(limit: _pageSize, skip: skip);
    return _db.transaction(() async {
      await _db.contactsDao.upsertFromServer(page.contacts);

      // Refreshing page one must not move paging back to page two.
      final oldSkip = await _db.syncMetaDao.get(SyncMetaKey.nextSkip) ?? 0;
      final nextSkip = max(oldSkip, skip + _pageSize);
      await _db.syncMetaDao.set(SyncMetaKey.nextSkip, nextSkip);
      await _db.syncMetaDao.set(SyncMetaKey.total, page.total);
      await _db.syncMetaDao.set(SyncMetaKey.lastRefreshedAt, DateTime.now());
      return nextSkip < page.total;
    });
  }

  @override
  Future<Failure?> searchRemote(String query) async {
    _searchToken?.cancel();
    final term = query.trim();
    if (term.isEmpty) return null;

    final token = _searchToken = CancelToken();
    try {
      await _guard(() async {
        final page = await _remote.search(
          term,
          limit: _pageSize,
          skip: 0,
          cancelToken: token,
        );
        await _db.contactsDao.upsertFromServer(page.contacts);
      });
      return null;
    } on Failure catch (failure) {
      return token.isCancelled ? null : failure;
    }
  }

  // ---- Changes: the contact and its queue item are saved in one
  // transaction, so there is never one without the other ----

  @override
  Future<String> createContact(ContactDraft draft) async {
    final localId = const Uuid().v4();
    await _saveChange(() async {
      // One below the lowest, so it shows at the top of the list.
      final sortIndex = await _db.contactsDao.minSortIndex() - 1;
      await _db.contactsDao.insertContact(
        draft
            .toLocalChange(DateTime.now())
            .copyWith(
              localId: Value(localId),
              isLocalOnly: const Value(true),
              sortIndex: Value(sortIndex),
            ),
      );
      await _enqueue(localId, SyncOperation.create, draft);
    });
    return localId;
  }

  @override
  Future<void> updateContact(String localId, ContactDraft draft) {
    return _saveChange(() async {
      await _checkExists(localId);
      await _db.contactsDao.updateFields(
        localId,
        draft.toLocalChange(DateTime.now()),
      );
      await _enqueue(localId, SyncOperation.update, draft);
    });
  }

  @override
  Future<void> deleteContact(String localId) {
    return _saveChange(() async {
      await _checkExists(localId);
      await _db.contactsDao.updateFields(
        localId,
        ContactsCompanion(
          isDeleted: const Value(true),
          syncStatus: const Value(SyncStatus.pending),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _enqueue(localId, SyncOperation.delete);
    });
  }

  @override
  Future<void> retryFailed() => _guard(_syncEngine.retryFailed);

  Future<void> _saveChange(Future<void> Function() change) async {
    await _guard(() => _db.transaction(change));
    // Not awaited: the change is saved, and syncing must not block the UI.
    unawaited(_syncEngine.flush());
  }

  Future<void> _checkExists(String localId) async {
    final contact = await _db.contactsDao.getContact(localId);
    if (contact == null) throw const NotFoundFailure();
  }

  /// Adds a change to the queue. Each contact has at most one item there, so
  /// if one is already waiting (or has failed) the change is merged into it:
  ///
  /// | waiting | new    | result                                  |
  /// |---------|--------|-----------------------------------------|
  /// | create  | update | create, with the new data               |
  /// | create  | delete | nothing: the server never knew about it |
  /// | update  | update | update, with the new data               |
  /// | update  | delete | delete                                  |
  /// | delete  | any    | rejected                                |
  Future<void> _enqueue(
    String localId,
    SyncOperation operation, [
    ContactDraft? draft,
  ]) async {
    final payload = jsonEncode(draft?.toJson() ?? const {});
    final waiting = await _db.syncQueueDao.pendingFor(localId);

    if (waiting == null) {
      await _db.syncQueueDao.enqueue(
        SyncQueueCompanion.insert(
          contactLocalId: localId,
          operation: operation,
          payload: payload,
          createdAt: DateTime.now(),
        ),
      );
      return;
    }

    final SyncOperation merged;
    switch ((waiting.operation, operation)) {
      case (SyncOperation.create, SyncOperation.delete):
        await _db.syncQueueDao.deleteItem(waiting.id);
        await _db.contactsDao.hardDelete(localId);
        return;
      case (SyncOperation.create, _):
        merged = SyncOperation.create;
      case (SyncOperation.update, _):
        merged = operation;
      case (SyncOperation.delete, _):
        throw const NotFoundFailure();
    }

    await _db.syncQueueDao.updateItem(
      waiting.copyWith(
        operation: merged,
        payload: payload,
        // Tells a running request that what it sent is out of date.
        revision: waiting.revision + 1,
        // New data gets a fresh start, even if the old data failed.
        attempts: 0,
        networkFailures: 0,
        nextAttemptAt: const Value(null),
        lastError: const Value(null),
      ),
    );
  }

  List<Contact> _toEntities(List<ContactRow> rows) => [
    for (final row in rows) row.toEntity(),
  ];

  /// Makes sure only [Failure]s leave this class.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Failure {
      rethrow;
    } on RemoteException catch (e) {
      throw e.toFailure();
    } on Exception catch (e) {
      // The only other source of exceptions is the database.
      throw CacheFailure(e);
    }
  }
}

final contactsRepositoryProvider = Provider<ContactsRepository>(
  (ref) => ContactsRepositoryImpl(
    ref.watch(appDatabaseProvider),
    ref.watch(contactsRemoteDataSourceProvider),
    ref.watch(connectivityServiceProvider),
    ref.watch(syncEngineProvider),
  ),
);
