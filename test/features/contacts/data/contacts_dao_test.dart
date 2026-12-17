import 'package:contacts_manager/features/contacts/data/datasources/local/app_database.dart';
import 'package:contacts_manager/features/contacts/data/datasources/local/contacts_dao.dart';
import 'package:contacts_manager/features/contacts/data/models/contact_dto.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ContactsDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.contactsDao;
  });
  tearDown(() => db.close());

  /// Simulates a local change to a contact that came from the server.
  Future<void> changeLocally(int remoteId, ContactsCompanion change) =>
      (db.update(
        db.contacts,
      )..where((c) => c.remoteId.equals(remoteId))).write(change);

  Future<ContactRow> rowFor(int remoteId) => (db.select(
    db.contacts,
  )..where((c) => c.remoteId.equals(remoteId))).getSingle();

  group('upsertFromServer', () {
    test(
      'inserts new contacts as synced, with an id based on the server id',
      () async {
        await dao.upsertFromServer([
          const ContactDto(id: 7, firstName: 'Ava', city: 'Pune'),
        ]);

        final row = await rowFor(7);
        expect(row.localId, 'remote-7');
        expect(row.firstName, 'Ava');
        expect(row.city, 'Pune');
        expect(row.syncStatus, SyncStatus.synced);
        expect(row.isLocalOnly, isFalse);
        expect(row.isDeleted, isFalse);
      },
    );

    test(
      'updates synced contacts, including fields the server cleared',
      () async {
        await dao.upsertFromServer([
          const ContactDto(id: 7, firstName: 'Ava', phone: '123'),
        ]);
        await dao.upsertFromServer([const ContactDto(id: 7, firstName: 'Eva')]);

        final row = await rowFor(7);
        expect(row.firstName, 'Eva');
        expect(row.phone, isNull);
      },
    );

    for (final status in [SyncStatus.pending, SyncStatus.failed]) {
      test('does not overwrite a ${status.name} contact', () async {
        await dao.upsertFromServer([const ContactDto(id: 7, firstName: 'Ava')]);
        await changeLocally(
          7,
          ContactsCompanion(
            firstName: const Value('My edit'),
            syncStatus: Value(status),
          ),
        );

        await dao.upsertFromServer([const ContactDto(id: 7, firstName: 'Ava')]);

        final row = await rowFor(7);
        expect(row.firstName, 'My edit');
        expect(row.syncStatus, status);
      });
    }

    test('does not overwrite an edited contact once it has synced', () async {
      await dao.upsertFromServer([const ContactDto(id: 7, firstName: 'Ava')]);
      await changeLocally(
        7,
        const ContactsCompanion(
          firstName: Value('My edit'),
          isLocallyModified: Value(true),
        ),
      );

      await dao.upsertFromServer([const ContactDto(id: 7, firstName: 'Ava')]);

      final row = await rowFor(7);
      expect(row.syncStatus, SyncStatus.synced);
      expect(row.firstName, 'My edit');
    });

    test('does not bring back a deleted contact, even once synced', () async {
      await dao.upsertFromServer([const ContactDto(id: 7, firstName: 'Ava')]);
      await changeLocally(7, const ContactsCompanion(isDeleted: Value(true)));

      await dao.upsertFromServer([const ContactDto(id: 7, firstName: 'Eva')]);

      final row = await rowFor(7);
      expect(row.isDeleted, isTrue);
      expect(row.firstName, 'Ava');
      expect(await dao.watchContacts(10).first, isEmpty);
    });
  });

  group('watchSearch', () {
    setUp(
      () => dao.upsertFromServer(const [
        ContactDto(
          id: 1,
          firstName: 'Emily',
          lastName: 'Johnson',
          email: 'ej@work.com',
        ),
        ContactDto(id: 2, firstName: 'Michael', lastName: 'Williams'),
        ContactDto(id: 3, firstName: 'Solo', email: 'solo_100%@home.com'),
      ]),
    );

    Future<List<int?>> search(String query) async => [
      for (final row in await dao.watchSearch(query).first) row.remoteId,
    ];

    test('matches first name, last name, full name and email', () async {
      expect(await search('Emily'), [1]);
      expect(await search('Williams'), [2]);
      expect(await search('ly john'), [1]);
      expect(await search('work.com'), [1]);
    });

    test('ignores case and surrounding spaces', () async {
      expect(await search('  eMiLy JOHNSON '), [1]);
      expect(await search('EJ@WORK'), [1]);
    });

    test('finds a contact with no last name', () async {
      expect(await search('solo'), [3]);
    });

    test('treats % _ and \\ as ordinary characters', () async {
      expect(await search('%'), [3]);
      expect(await search('_'), [3]);
      expect(await search(r'\'), isEmpty);
    });

    test('leaves out deleted contacts', () async {
      await changeLocally(1, const ContactsCompanion(isDeleted: Value(true)));
      expect(await search('Emily'), isEmpty);
    });
  });

  test('watchContacts follows the server order and the limit', () async {
    // As when a search saves contact 9 before its page has been loaded.
    await dao.upsertFromServer([const ContactDto(id: 9, firstName: 'I')]);
    await dao.upsertFromServer(const [
      ContactDto(id: 1, firstName: 'A'),
      ContactDto(id: 2, firstName: 'B'),
    ]);

    final all = await dao.watchContacts(10).first;
    expect(all.map((c) => c.remoteId), [1, 2, 9]);
    expect(await dao.watchContacts(2).first, hasLength(2));
  });

  test('watchContact emits null once the contact is deleted', () async {
    await dao.upsertFromServer([const ContactDto(id: 7, firstName: 'Ava')]);
    final names = dao.watchContact('remote-7').map((c) => c?.firstName);
    final expectation = expectLater(names, emitsInOrder(['Ava', null]));

    // Let the first value arrive before changing the row.
    await dao.watchContact('remote-7').first;
    await changeLocally(7, const ContactsCompanion(isDeleted: Value(true)));

    await expectation;
    expect(await dao.getContact('remote-7'), isNull);
  });

  test('watchFailedCount includes contacts whose delete failed', () async {
    await dao.upsertFromServer(const [
      ContactDto(id: 1, firstName: 'A'),
      ContactDto(id: 2, firstName: 'B'),
    ]);
    expect(await dao.watchFailedCount().first, 0);

    await changeLocally(
      1,
      const ContactsCompanion(
        isDeleted: Value(true),
        syncStatus: Value(SyncStatus.failed),
      ),
    );
    expect(await dao.watchFailedCount().first, 1);
  });

  test('min and max sortIndex', () async {
    expect(await dao.minSortIndex(), 0);
    expect(await dao.maxSortIndex(), 0);

    await dao.upsertFromServer(const [
      ContactDto(id: 3, firstName: 'A'),
      ContactDto(id: 8, firstName: 'B'),
    ]);
    expect(await dao.minSortIndex(), 3);
    expect(await dao.maxSortIndex(), 8);
  });
}
