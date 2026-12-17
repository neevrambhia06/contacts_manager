import '../entities/contact.dart';
import '../entities/contact_draft.dart';

/// The app's only access to contacts.
///
/// Contacts are always read from the local database. Methods that use the
/// network return no contacts: they save what they fetch, and the `watch`
/// streams emit the change. Errors are thrown as a `Failure`.
abstract interface class ContactsRepository {
  /// The first [limit] contacts. The list grows by raising [limit].
  Stream<List<Contact>> watchContacts({required int limit});

  /// Fetches the next page. Returns false when there are no more pages.
  Future<bool> loadNextPage();

  /// Fetches page one again, keeping local changes that have not synced.
  Future<void> refresh();

  /// Fetches server matches for [query] into the local database, where
  /// [watchSearch] picks them up.
  ///
  /// A new call cancels the previous one, which then completes normally,
  /// because being replaced by a newer search is not an error.
  Future<void> searchRemote(String query);

  /// Local contacts whose name or email matches [query]. Works offline.
  Stream<List<Contact>> watchSearch(String query);

  /// Returns null if the contact does not exist or was deleted.
  Future<Contact?> getContact(String localId);

  /// Emits null once the contact is deleted.
  Stream<Contact?> watchContact(String localId);

  /// Saves locally and queues the sync. Returns the new contact's local id.
  Future<String> createContact(ContactDraft draft);

  /// Saves locally and queues the sync.
  Future<void> updateContact(String localId, ContactDraft draft);

  /// Hides the contact immediately and queues the sync.
  Future<void> deleteContact(String localId);

  /// How many changes ran out of automatic retries.
  Stream<int> watchFailedCount();

  /// Puts every failed change back in the queue and tries again.
  Future<void> retryFailed();
}
