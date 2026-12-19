import 'package:contacts_manager/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void check(
    String name,
    String? Function(String) validate, {
    required List<String> valid,
    required Map<String, String> invalid,
  }) {
    group(name, () {
      for (final text in valid) {
        test('accepts "$text"', () => expect(validate(text), isNull));
      }
      invalid.forEach((text, error) {
        test('rejects "$text"', () => expect(validate(text), error));
      });
    });
  }

  const tooLong = 'Use at most 50 characters';

  check(
    'first name',
    validateFirstName,
    valid: ['Ava', ' Ava ', '李', 'a' * 50, ' ${'a' * 50} ', '👩‍👩‍👧' * 50],
    invalid: {
      '': 'Enter a first name',
      '   ': 'Enter a first name',
      'a' * 51: tooLong,
    },
  );

  check(
    'last name',
    validateLastName,
    valid: ['', '   ', "O'Neil", 'a' * 50],
    invalid: {'a' * 51: tooLong},
  );

  const badEmail = 'Enter an email like name@example.com';
  check(
    'email',
    validateEmail,
    valid: ['a@b.co', ' ava.stone+work@mail.example.com ', 'zoë@exämple.de'],
    invalid: {
      '': 'Enter an email address',
      ' ': 'Enter an email address',
      'ava': badEmail,
      'ava@example': badEmail,
      '@example.com': badEmail,
      'ava@': badEmail,
      'ava@example.': badEmail,
      'ava@example..com': badEmail,
      'ava@@example.com': badEmail,
      'ava stone@example.com': badEmail,
    },
  );

  const badCharacters = 'Use only digits, spaces, + - ( )';
  const badLength = 'Enter 7 to 15 digits';
  check(
    'phone',
    validatePhone,
    valid: [
      '1234567',
      '123456789012345',
      '+81 965-431-3024',
      ' (020) 7946 0958 ',
    ],
    invalid: {
      '': 'Enter a phone number',
      '  ': 'Enter a phone number',
      '123456': badLength,
      '1234567890123456': badLength,
      '+-() ': badLength,
      '12345 - 6': badLength,
      '555-CALL-NOW': badCharacters,
      '1234567x89': badCharacters,
      '123.456.7890': badCharacters,
    },
  );
}
