import 'package:contacts_manager/features/contacts/data/datasources/local/app_database.dart';
import 'package:contacts_manager/features/contacts/data/models/contact_dto.dart';
import 'package:contacts_manager/features/contacts/data/models/contact_mappers.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'every field survives from DTO through the database to entity',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final now = DateTime(2026);
      const dto = ContactDto(
        id: 1,
        firstName: 'Emily',
        lastName: 'Johnson',
        email: 'e@x.com',
        phone: '+81 965',
        imageUrl: 'https://x.com/1.png',
        city: 'Phoenix',
        company: 'Acme',
        birthDate: '1996-5-30',
        gender: 'female',
      );

      final row = await db.into(db.contacts).insertReturning(dto.toNewRow(now));

      expect(
        row.toEntity(),
        Contact(
          localId: 'remote-1',
          remoteId: 1,
          firstName: 'Emily',
          lastName: 'Johnson',
          email: 'e@x.com',
          phone: '+81 965',
          imageUrl: 'https://x.com/1.png',
          city: 'Phoenix',
          company: 'Acme',
          birthDate: DateTime(1996, 5, 30),
          gender: 'female',
          syncStatus: SyncStatus.synced,
          isLocalOnly: false,
          updatedAt: now,
        ),
      );
    },
  );

  test('parseBirthDate accepts one or two digits and rejects the rest', () {
    expect(parseBirthDate('1996-5-3'), DateTime(1996, 5, 3));
    expect(parseBirthDate('1996-12-30'), DateTime(1996, 12, 30));
    for (final invalid in [null, '', '1996', '1996-2-31', '1996-x-1']) {
      expect(parseBirthDate(invalid), isNull, reason: '$invalid');
    }
  });
}
