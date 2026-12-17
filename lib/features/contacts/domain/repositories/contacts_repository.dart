import '../../../../core/error/failures.dart';
import '../entities/contact.dart';
import '../entities/contact_draft.dart';

/// Changes that are queued and will be sent without the user doing anything.
/// `isConnectionDown` is true if the last try could not reach the server.
typedef PendingChanges = ({int count, bool isConnectionDown});

/// The app's only access to contacts.
///
/// Contacts are always read from the local database. Methods that use the
/// network return no contacts: they save what they fetch, and the `watch`
/// streams emit the change. Errors are thrown as a `Failure`.
abstract interface class ContactsRepository {
  /// The first [limit] contacts. The list grows by raising [limit].
  Stream<List<Contact>> watchContacts({required int limit});

  /// Fetches the next page. Returns false when there are no more pages.
  /// Calling it while a page is loading waits for that same page.
  Future<bool> loadNextPage();

  /// Fetches page one again, keeping local changes that have not synced.
  Future<void> refresh();

  /// Fetches server matches for [query] into the local database, where
  /// [watchSearch] picks them up.
  ///
  /// Returns the failure and does not throw it, because [watchSearch] still
  /// has local results to show. Returns null on success, and also when a newer
  /// call cancelled this one.
  Future<Failure?> searchRemote(String query);

  /// Local contacts whose name or email matches [query]. Works offline.
  Stream<List<Contact>> watchSearch(String query);

  /// Returns null if the contact does not exist or was deleted.
  Future<Contact?> getContact(String localId);

  /// Emits null once the contact is deleted.
  Stream<Contact?> watchContact(String localId);

  /// Saves locally and queues the sync. Returns the new contact's local id.
  Future<String> createContact(ContactDraft draft);

  /// Saves locally and queues the sync. Throws a [NotFoundFailure] if the
  /// contact was deleted.
  Future<void> updateContact(String localId, ContactDraft draft);

  /// Hides the contact immediately and queues the sync. Throws a
  /// [NotFoundFailure] if it was already deleted.
  Future<void> deleteContact(String localId);

  /// How many contacts have a change that failed to sync.
  Stream<int> watchFailedCount();

  Stream<PendingChanges> watchPendingChanges();

  /// Puts every failed change back in the queue and tries again.
  Future<void> retryFailed();
}
