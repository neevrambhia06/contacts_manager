import 'package:freezed_annotation/freezed_annotation.dart';

part 'contact_draft.freezed.dart';

/// The fields a user can edit in the form.
///
/// Create and update take this instead of a full `Contact`, so the UI cannot
/// set ids or sync status. Only the repository does that.
@freezed
abstract class ContactDraft with _$ContactDraft {
  const factory ContactDraft({
    required String firstName,
    String? lastName,
    String? email,
    String? phone,
    String? city,
    String? company,
  }) = _ContactDraft;
}
