import 'package:drift/drift.dart';

import '../../domain/entities/contact.dart';
import '../../domain/entities/contact_draft.dart';
import '../../domain/entities/sync_status.dart';
import '../datasources/local/app_database.dart';
import 'contact_dto.dart';

extension ContactDtoMapper on ContactDto {
  /// Only the fields the server owns, for updating a row we already have.
  /// Missing values are written as null, so cleared fields are cleared here.
  ContactsCompanion toUpdatedFields(DateTime now) => ContactsCompanion(
    firstName: Value(firstName),
    lastName: Value(lastName),
    email: Value(email),
    phone: Value(phone),
    imageUrl: Value(imageUrl),
    city: Value(city),
    company: Value(company),
    birthDate: Value(birthDate),
    gender: Value(gender),
    updatedAt: Value(now),
  );

  ContactsCompanion toNewRow(DateTime now) => toUpdatedFields(now).copyWith(
    localId: Value('remote-$id'),
    remoteId: Value(id),
    syncStatus: const Value(SyncStatus.synced),
    // The server lists contacts by id. Using the id as position keeps that
    // order even when a search saves a contact before its page is loaded.
    sortIndex: Value(id),
  );
}

extension ContactDraftMapper on ContactDraft {
  /// The fields to save when the user creates or edits a contact.
  ContactsCompanion toLocalChange(DateTime now) => ContactsCompanion(
    firstName: Value(firstName),
    lastName: Value(lastName),
    email: Value(email),
    phone: Value(phone),
    city: Value(city),
    company: Value(company),
    syncStatus: const Value(SyncStatus.pending),
    isLocallyModified: const Value(true),
    updatedAt: Value(now),
  );
}

extension ContactRowMapper on ContactRow {
  Contact toEntity() => Contact(
    localId: localId,
    remoteId: remoteId,
    firstName: firstName,
    lastName: lastName,
    email: email,
    phone: phone,
    imageUrl: imageUrl,
    city: city,
    company: company,
    birthDate: parseBirthDate(birthDate),
    gender: gender,
    syncStatus: syncStatus,
    isLocalOnly: isLocalOnly,
    updatedAt: updatedAt,
  );
}

/// Reads dates like "1996-5-30". `DateTime.parse` rejects those because it
/// needs two-digit months and days. Returns null for anything invalid.
DateTime? parseBirthDate(String? text) {
  final parts = text?.split('-').map(int.tryParse).toList();
  if (parts case [final int year, final int month, final int day]) {
    final date = DateTime(year, month, day);
    // DateTime turns Feb 31 into Mar 2, so check that nothing moved.
    if (date.month == month && date.day == day) return date;
  }
  return null;
}
