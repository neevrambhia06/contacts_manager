import 'package:freezed_annotation/freezed_annotation.dart';

import 'sync_status.dart';

part 'contact.freezed.dart';

@freezed
abstract class Contact with _$Contact {
  const factory Contact({
    /// Generated on the device, so a contact has a stable id before (and
    /// whether or not) the server ever gives it one.
    required String localId,
    int? remoteId,
    required String firstName,
    String? lastName,
    String? email,
    String? phone,
    String? imageUrl,
    String? city,
    String? company,
    DateTime? birthDate,
    String? gender,
    required SyncStatus syncStatus,

    /// True for contacts created on this device. It stays true after the
    /// create has synced: dummyjson returns a [remoteId] but stores nothing,
    /// so an update or delete sent to that id would get a 404.
    required bool isLocalOnly,
    required DateTime updatedAt,
  }) = _Contact;

  // Freezed needs this constructor to allow the getter below.
  const Contact._();

  String get fullName => '$firstName ${lastName ?? ''}'.trim();
}
