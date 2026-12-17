import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/domain/entities/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Contact contact({required String firstName, String? lastName}) => Contact(
    localId: 'a',
    firstName: firstName,
    lastName: lastName,
    syncStatus: SyncStatus.synced,
    isLocalOnly: false,
    updatedAt: DateTime(2026),
  );

  group('fullName', () {
    test('joins first and last name', () {
      expect(
        contact(firstName: 'Emily', lastName: 'Ray').fullName,
        'Emily Ray',
      );
    });

    test('has no stray spaces when a part is missing', () {
      expect(contact(firstName: 'Emily').fullName, 'Emily');
      expect(contact(firstName: 'Emily', lastName: '').fullName, 'Emily');
      expect(contact(firstName: '', lastName: 'Ray').fullName, 'Ray');
    });
  });
}
