import '../../domain/entities/contact_draft.dart';

/// The JSON the API expects when creating or updating a contact.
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
