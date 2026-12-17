import 'package:contacts_manager/features/contacts/data/models/contact_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ContactDto.fromJson', () {
    test('reads a full dummyjson user', () {
      // Copied from GET /users/1, shortened to one unused field per level.
      final dto = ContactDto.fromJson({
        'id': 1,
        'firstName': 'Emily',
        'lastName': 'Johnson',
        'age': 29,
        'email': 'emily.johnson@x.dummyjson.com',
        'phone': '+81 965-431-3024',
        'image': 'https://dummyjson.com/icon/emilys/128',
        'address': {'city': 'Phoenix', 'state': 'Mississippi'},
        'company': {
          'name': 'Dooley, Kozey and Cronin',
          'address': {'city': 'San Francisco'},
        },
        'birthDate': '1996-5-30',
        'gender': 'female',
      });

      expect(
        dto,
        const ContactDto(
          id: 1,
          firstName: 'Emily',
          lastName: 'Johnson',
          email: 'emily.johnson@x.dummyjson.com',
          phone: '+81 965-431-3024',
          imageUrl: 'https://dummyjson.com/icon/emilys/128',
          city: 'Phoenix',
          company: 'Dooley, Kozey and Cronin',
          birthDate: '1996-5-30',
          gender: 'female',
        ),
      );
    });

    test('missing fields become null', () {
      expect(
        ContactDto.fromJson({'id': 2, 'firstName': 'Michael'}),
        const ContactDto(id: 2, firstName: 'Michael'),
      );
    });

    test('null, blank and wrongly typed fields do not throw', () {
      final dto = ContactDto.fromJson({
        'id': 3,
        'firstName': null,
        'lastName': '  ',
        'email': 42,
        'phone': null,
        'image': ['x'],
        'address': 'Main Street',
        'company': {'name': null},
        'birthDate': false,
        'gender': '',
      });

      expect(dto, const ContactDto(id: 3, firstName: ''));
    });
  });
}
