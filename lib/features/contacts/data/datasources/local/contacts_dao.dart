import 'package:drift/drift.dart';

import '../../../domain/entities/sync_status.dart';
import '../../models/contact_dto.dart';
import '../../models/contact_mappers.dart';
import 'app_database.dart';
import 'tables.dart';

part 'contacts_dao.g.dart';

@DriftAccessor(tables: [Contacts])
class ContactsDao extends DatabaseAccessor<AppDatabase>
    with _$ContactsDaoMixin {
  ContactsDao(super.attachedDatabase);

  Stream<List<ContactRow>> watchContacts(int limit) =>
      (_visibleInOrder()..limit(limit)).watch();

  /// LIKE ignores case for English letters only, so "é" does not match "É".
  Stream<List<ContactRow>> watchSearch(String query) {
    final pattern = '%${_escapeLike(query.trim())}%';
    Expression<bool> matches(Expression<String> text) =>
        text.like(pattern, escapeChar: r'\');

    return (_visibleInOrder()..where(
          (c) =>
              matches(c.firstName) |
              matches(c.lastName) |
              matches(c.firstName + const Constant(' ') + c.lastName) |
              matches(c.email),
        ))
        .watch();
  }

  Stream<ContactRow?> watchContact(String localId) =>
      _visibleById(localId).watchSingleOrNull();

  Future<ContactRow?> getContact(String localId) =>
      _visibleById(localId).getSingleOrNull();

  /// For syncing, which also has to send deletes.
  Future<ContactRow> getRowEvenIfDeleted(String localId) =>
      (select(contacts)..where((c) => c.localId.equals(localId))).getSingle();

  /// Saves contacts from the server without losing local changes: rows that
  /// were edited or deleted here, or have not synced, are left alone.
  Future<void> upsertFromServer(List<ContactDto> dtos) {
    final now = DateTime.now();
    return transaction(() async {
      for (final dto in dtos) {
        final existing = await (select(
          contacts,
        )..where((c) => c.remoteId.equals(dto.id))).getSingleOrNull();

        if (existing == null) {
          await into(contacts).insert(dto.toNewRow(now));
        } else if (existing.syncStatus == SyncStatus.synced &&
            !existing.isDeleted &&
            !existing.isLocallyModified) {
          await (update(contacts)
                ..where((c) => c.localId.equals(existing.localId)))
              .write(dto.toUpdatedFields(now));
        }
      }
    });
  }

  Future<void> insertContact(ContactsCompanion row) =>
      into(contacts).insert(row);

  Future<void> updateFields(String localId, ContactsCompanion fields) =>
      (update(contacts)..where((c) => c.localId.equals(localId))).write(fields);

  Future<void> markFailedAsPending() =>
      (update(
        contacts,
      )..where((c) => c.syncStatus.equalsValue(SyncStatus.failed))).write(
        const ContactsCompanion(syncStatus: Value(SyncStatus.pending)),
      );

  /// Removes the row for good. To hide a contact, set `isDeleted` instead.
  Future<void> hardDelete(String localId) =>
      (delete(contacts)..where((c) => c.localId.equals(localId))).go();

  /// Includes deleted contacts, as the user must know when a delete failed.
  Stream<int> watchFailedCount() {
    final count = contacts.localId.count();
    final query = selectOnly(contacts)
      ..addColumns([count])
      ..where(contacts.syncStatus.equalsValue(SyncStatus.failed));
    return query.map((row) => row.read(count)!).watchSingle();
  }

  /// Returns 0 when there are no contacts.
  Future<int> minSortIndex() => _readSortIndex(contacts.sortIndex.min());

  /// Returns 0 when there are no contacts.
  Future<int> maxSortIndex() => _readSortIndex(contacts.sortIndex.max());

  Future<int> _readSortIndex(Expression<int> expression) async {
    final row = await (selectOnly(
      contacts,
    )..addColumns([expression])).getSingle();
    return row.read(expression) ?? 0;
  }

  SimpleSelectStatement<$ContactsTable, ContactRow> _visibleInOrder() =>
      select(contacts)
        ..where((c) => c.isDeleted.not())
        ..orderBy([(c) => OrderingTerm.asc(c.sortIndex)]);

  SimpleSelectStatement<$ContactsTable, ContactRow> _visibleById(
    String localId,
  ) =>
      select(contacts)
        ..where((c) => c.localId.equals(localId) & c.isDeleted.not());

  /// Makes `%` and `_` match themselves instead of acting as wildcards.
  String _escapeLike(String text) =>
      text.replaceAllMapped(RegExp(r'[\\%_]'), (match) => '\\${match[0]}');
}
