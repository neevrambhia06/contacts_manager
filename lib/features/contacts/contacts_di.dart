import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/repositories/contacts_repository_impl.dart';
import 'domain/usecases/contact_usecases.dart';

// Connects the domain to the data layer. The presentation layer imports only
// this file, so it never sees a data class. Tests replace everything below by
// overriding `contactsRepositoryProvider`.

final watchContactsProvider = Provider(
  (ref) => WatchContacts(ref.watch(contactsRepositoryProvider)),
);

final loadNextPageProvider = Provider(
  (ref) => LoadNextPage(ref.watch(contactsRepositoryProvider)),
);

final refreshContactsProvider = Provider(
  (ref) => RefreshContacts(ref.watch(contactsRepositoryProvider)),
);

final searchRemoteProvider = Provider(
  (ref) => SearchRemote(ref.watch(contactsRepositoryProvider)),
);

final watchSearchProvider = Provider(
  (ref) => WatchSearch(ref.watch(contactsRepositoryProvider)),
);

final watchContactProvider = Provider(
  (ref) => WatchContact(ref.watch(contactsRepositoryProvider)),
);

final getContactProvider = Provider(
  (ref) => GetContact(ref.watch(contactsRepositoryProvider)),
);

final createContactProvider = Provider(
  (ref) => CreateContact(ref.watch(contactsRepositoryProvider)),
);

final updateContactProvider = Provider(
  (ref) => UpdateContact(ref.watch(contactsRepositoryProvider)),
);

final deleteContactProvider = Provider(
  (ref) => DeleteContact(ref.watch(contactsRepositoryProvider)),
);

final watchFailedCountProvider = Provider(
  (ref) => WatchFailedCount(ref.watch(contactsRepositoryProvider)),
);

final watchPendingChangesProvider = Provider(
  (ref) => WatchPendingChanges(ref.watch(contactsRepositoryProvider)),
);

final retryFailedProvider = Provider(
  (ref) => RetryFailed(ref.watch(contactsRepositoryProvider)),
);
