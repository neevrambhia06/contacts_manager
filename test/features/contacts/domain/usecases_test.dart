import 'package:contacts_manager/core/error/failures.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact_draft.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:contacts_manager/features/contacts/domain/repositories/contacts_repository.dart';
import 'package:contacts_manager/features/contacts/domain/usecases/contact_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockContactsRepository extends Mock implements ContactsRepository {}

void main() {
  late MockContactsRepository repository;

  const draft = ContactDraft(firstName: 'Emily', email: 'emily@example.com');
  final contact = Contact(
    localId: 'a',
    firstName: 'Emily',
    syncStatus: SyncStatus.synced,
    isLocalOnly: false,
    updatedAt: DateTime(2026),
  );

  // Stubs use exact arguments, so a use case that passes anything else gets
  // no stubbed answer and its test fails.
  setUp(() => repository = MockContactsRepository());

  test('WatchContacts', () {
    when(() => repository.watchContacts(limit: 20))
        .thenAnswer((_) => Stream.value([contact]));

    expect(WatchContacts(repository)(limit: 20), emits([contact]));
  });

  test('LoadNextPage', () async {
    when(() => repository.loadNextPage()).thenAnswer((_) async => true);

    expect(await LoadNextPage(repository)(), isTrue);
  });

  test('RefreshContacts', () async {
    when(() => repository.refresh()).thenAnswer((_) async {});

    await RefreshContacts(repository)();

    verify(() => repository.refresh()).called(1);
  });

  test('SearchRemote', () async {
    when(() => repository.searchRemote('emi'))
        .thenAnswer((_) async => const NetworkFailure());

    expect(await SearchRemote(repository)('emi'), isA<NetworkFailure>());
  });

  test('WatchSearch', () {
    when(() => repository.watchSearch('emi'))
        .thenAnswer((_) => Stream.value([contact]));

    expect(WatchSearch(repository)('emi'), emits([contact]));
  });

  test('GetContact', () async {
    when(() => repository.getContact('a')).thenAnswer((_) async => contact);

    expect(await GetContact(repository)('a'), contact);
  });

  test('WatchContact', () {
    when(() => repository.watchContact('a'))
        .thenAnswer((_) => Stream.value(contact));

    expect(WatchContact(repository)('a'), emits(contact));
  });

  test('CreateContact', () async {
    when(() => repository.createContact(draft)).thenAnswer((_) async => 'a');

    expect(await CreateContact(repository)(draft), 'a');
  });

  test('UpdateContact', () async {
    when(() => repository.updateContact('a', draft)).thenAnswer((_) async {});

    await UpdateContact(repository)('a', draft);

    verify(() => repository.updateContact('a', draft)).called(1);
  });

  test('DeleteContact', () async {
    when(() => repository.deleteContact('a')).thenAnswer((_) async {});

    await DeleteContact(repository)('a');

    verify(() => repository.deleteContact('a')).called(1);
  });

  test('WatchFailedCount', () {
    when(() => repository.watchFailedCount())
        .thenAnswer((_) => Stream.value(2));

    expect(WatchFailedCount(repository)(), emits(2));
  });

  test('WatchPendingChanges', () {
    const pending = (count: 2, isConnectionDown: true);
    when(() => repository.watchPendingChanges())
        .thenAnswer((_) => Stream.value(pending));

    expect(WatchPendingChanges(repository)(), emits(pending));
  });

  test('RetryFailed', () async {
    when(() => repository.retryFailed()).thenAnswer((_) async {});

    await RetryFailed(repository)();

    verify(() => repository.retryFailed()).called(1);
  });
}
