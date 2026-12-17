/// One class per thing the user can do. Each is a `call()`-able wrapper, so
/// the presentation layer depends on single actions and not on the whole
/// repository.
library;

import '../../../../core/error/failures.dart';
import '../entities/contact.dart';
import '../entities/contact_draft.dart';
import '../repositories/contacts_repository.dart';

class WatchContacts {
  const WatchContacts(this._repository);
  final ContactsRepository _repository;

  Stream<List<Contact>> call({required int limit}) =>
      _repository.watchContacts(limit: limit);
}

class LoadNextPage {
  const LoadNextPage(this._repository);
  final ContactsRepository _repository;

  Future<bool> call() => _repository.loadNextPage();
}

class RefreshContacts {
  const RefreshContacts(this._repository);
  final ContactsRepository _repository;

  Future<void> call() => _repository.refresh();
}

class SearchRemote {
  const SearchRemote(this._repository);
  final ContactsRepository _repository;

  Future<Failure?> call(String query) => _repository.searchRemote(query);
}

class WatchSearch {
  const WatchSearch(this._repository);
  final ContactsRepository _repository;

  Stream<List<Contact>> call(String query) => _repository.watchSearch(query);
}

class GetContact {
  const GetContact(this._repository);
  final ContactsRepository _repository;

  Future<Contact?> call(String localId) => _repository.getContact(localId);
}

class WatchContact {
  const WatchContact(this._repository);
  final ContactsRepository _repository;

  Stream<Contact?> call(String localId) => _repository.watchContact(localId);
}

class CreateContact {
  const CreateContact(this._repository);
  final ContactsRepository _repository;

  Future<String> call(ContactDraft draft) => _repository.createContact(draft);
}

class UpdateContact {
  const UpdateContact(this._repository);
  final ContactsRepository _repository;

  Future<void> call(String localId, ContactDraft draft) =>
      _repository.updateContact(localId, draft);
}

class DeleteContact {
  const DeleteContact(this._repository);
  final ContactsRepository _repository;

  Future<void> call(String localId) => _repository.deleteContact(localId);
}

class WatchFailedCount {
  const WatchFailedCount(this._repository);
  final ContactsRepository _repository;

  Stream<int> call() => _repository.watchFailedCount();
}

class WatchPendingChanges {
  const WatchPendingChanges(this._repository);
  final ContactsRepository _repository;

  Stream<PendingChanges> call() => _repository.watchPendingChanges();
}

class RetryFailed {
  const RetryFailed(this._repository);
  final ContactsRepository _repository;

  Future<void> call() => _repository.retryFailed();
}
