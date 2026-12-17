import 'dart:convert';

import '../../domain/entities/contact_draft.dart';

/// The JSON the API expects when creating or updating a contact. The sync
/// queue stores the same JSON, and [draftFromPayload] reads it back.
extension ContactDraftJson on ContactDraft {
  /// Empty fields are sent as null and not left out, because leaving one out
  /// tells the API to keep the old value.
  Map<String, Object?> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phone': phone,
    'address': {'city': city},
    'company': {'name': company},
  };
}

/// Casts without checks because only this app writes these payloads.
ContactDraft draftFromPayload(String payload) {
  final json = jsonDecode(payload) as Map<String, dynamic>;
  return ContactDraft(
    firstName: json['firstName'] as String,
    lastName: json['lastName'] as String?,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    city: (json['address'] as Map<String, dynamic>)['city'] as String?,
    company: (json['company'] as Map<String, dynamic>)['name'] as String?,
  );
}
