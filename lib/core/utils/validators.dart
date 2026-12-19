import 'package:flutter/widgets.dart' show StringCharacters;

// Each returns what is wrong with the text, or null if it is valid.

const _maxNameLength = 50;

// Only catches typos. Whether an address exists cannot be told from its text.
final _email = RegExp(r'^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$');
final _phoneCharacters = RegExp(r'^[0-9 +\-()]+$');
final _notDigits = RegExp('[^0-9]');

String? validateFirstName(String text) =>
    text.trim().isEmpty ? 'Enter a first name' : _validateNameLength(text);

String? validateLastName(String text) => _validateNameLength(text);

String? validateEmail(String text) {
  final email = text.trim();
  if (email.isEmpty) return 'Enter an email address';
  if (!_email.hasMatch(email)) return 'Enter an email like name@example.com';
  return null;
}

String? validatePhone(String text) {
  final phone = text.trim();
  if (phone.isEmpty) return 'Enter a phone number';
  if (!_phoneCharacters.hasMatch(phone)) {
    return 'Use only digits, spaces, + - ( )';
  }
  final digits = phone.replaceAll(_notDigits, '').length;
  if (digits < 7 || digits > 15) return 'Enter 7 to 15 digits';
  return null;
}

String? _validateNameLength(String text) =>
    // `characters` counts an emoji or accented letter as one.
    text.trim().characters.length > _maxNameLength
    ? 'Use at most $_maxNameLength characters'
    : null;
