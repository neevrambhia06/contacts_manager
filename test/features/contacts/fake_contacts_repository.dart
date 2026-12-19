import 'dart:async';

import 'package:contacts_manager/core/error/failures.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact_draft.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:contacts_manager/features/contacts/domain/repositories/contacts_repository.dart';

/// A synced contact from the server, named "Contact [id]" by default.
Contact testContact(int id, {String? firstName}) => Contact(
  localId: 'remote-$id',
  remoteId: id,
  firstName: firstName ?? 'Contact $id',
  syncStatus: SyncStatus.synced,
  isLocalOnly: false,
  updatedAt: DateTime(2026),
);

/// Keeps contacts in memory. Tests decide what the "server" does by setting
/// the `on...` functions.
class FakeContactsRepository implements ContactsRepository {
  final _changes = StreamController<void>.broadcast();
  List<Contact> _saved = [];
  int _failedCount = 0;
  PendingChanges _pending = (count: 0, isConnectionDown: false);

  Future<bool> Function() onLoadNextPage = () async => false;
  Future<void> Function() onRefresh = () async {};
  Future<Failure?> Function(String query) onSearchRemote = (_) async => null;

  /// Runs before a create, update or delete is saved.
  Future<void> Function() onChange = () async {};
  final created = <ContactDraft>[];
  final updated = <(String, ContactDraft)>[];
  final deleted = <String>[];
  int loadCalls = 0;
  int retryCalls = 0;

  void save(List<Contact> contacts) {
    _saved = [..._saved, ...contacts];
    _changes.add(null);
  }

  /// Saves contacts with ids from [first] to [last].
  void savePage(int first, int last) =>
      save([for (var id = first; id <= last; id++) testContact(id)]);

  void setSyncStatus({
    int failed = 0,
    PendingChanges pending = (count: 0, isConnectionDown: false),
  }) {
    _failedCount = failed;
    _pending = pending;
    _changes.add(null);
  }

  /// Emits the current value, and again after every change, like drift.
  Stream<T> _watch<T>(T Function() read) => Stream.multi((controller) {
    controller.add(read());
    final changes = _changes.stream.listen((_) => controller.add(read()));
    // Not a tear-off: the future it returns never completes in widget tests.
    controller.onCancel = () {
      changes.cancel();
    };
  });

  @override
  Stream<List<Contact>> watchContacts({required int limit}) =>
      _watch(() => _saved.take(limit).toList());

  @override
  Stream<List<Contact>> watchSearch(String query) => _watch(
    () => [
      for (final contact in _saved)
        if (contact.fullName.toLowerCase().contains(query.toLowerCase()))
          contact,
    ],
  );

  @override
  Future<bool> loadNextPage() {
    loadCalls++;
    return onLoadNextPage();
  }

  @override
  Future<void> refresh() => onRefresh();

  @override
  Future<Failure?> searchRemote(String query) => onSearchRemote(query);

  @override
  Stream<int> watchFailedCount() => _watch(() => _failedCount);

  @override
  Stream<PendingChanges> watchPendingChanges() => _watch(() => _pending);

  @override
  Future<void> retryFailed() async => retryCalls++;

  @override
  Future<Contact?> getContact(String localId) => watchContact(localId).first;

  @override
  Stream<Contact?> watchContact(String localId) => _watch(
    () => _saved.where((contact) => contact.localId == localId).firstOrNull,
  );

  @override
  Future<String> createContact(ContactDraft draft) async {
    created.add(draft);
    await onChange();
    return 'new-${created.length}';
  }

  @override
  Future<void> updateContact(String localId, ContactDraft draft) async {
    updated.add((localId, draft));
    await onChange();
  }

  @override
  Future<void> deleteContact(String localId) async {
    deleted.add(localId);
    await onChange();
    _saved = [
      for (final contact in _saved)
        if (contact.localId != localId) contact,
    ];
    _changes.add(null);
  }
}
