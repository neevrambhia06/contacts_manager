import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/validators.dart';
import '../../contacts_di.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/contact_draft.dart';

part 'contact_form_notifier.freezed.dart';

/// The fields of the form, in the order they are shown.
enum ContactField { firstName, lastName, email, phone, city, company }

@freezed
abstract class ContactFormState with _$ContactFormState {
  const factory ContactFormState({
    /// What the form showed when it opened.
    required Map<ContactField, String> initialTexts,
    required Map<ContactField, String> texts,

    /// The fields that may show an error: those the user has left, or all of
    /// them after trying to save.
    @Default({}) Set<ContactField> checkedFields,

    /// Stays true after a successful save, until the screen has closed.
    @Default(false) bool isSubmitting,
  }) = _ContactFormState;

  factory ContactFormState.of(Contact? contact) {
    final texts = {
      ContactField.firstName: contact?.firstName ?? '',
      ContactField.lastName: contact?.lastName ?? '',
      ContactField.email: contact?.email ?? '',
      ContactField.phone: contact?.phone ?? '',
      ContactField.city: contact?.city ?? '',
      ContactField.company: contact?.company ?? '',
    };
    return ContactFormState(initialTexts: texts, texts: texts);
  }

  // Freezed needs this constructor to allow the getters below.
  const ContactFormState._();

  ContactDraft get draft => _toDraft(texts);

  /// Compares what would be saved, so an added space is not a change.
  bool get hasChanges => draft != _toDraft(initialTexts);

  ContactField? get firstInvalidField => ContactField.values
      .where((field) => _validate(field) != null)
      .firstOrNull;

  /// The error to show under [field], if any.
  String? errorFor(ContactField field) =>
      checkedFields.contains(field) ? _validate(field) : null;

  String? _validate(ContactField field) {
    final text = texts[field]!;
    return switch (field) {
      ContactField.firstName => validateFirstName(text),
      ContactField.lastName => validateLastName(text),
      ContactField.email => validateEmail(text),
      ContactField.phone => validatePhone(text),
      ContactField.city || ContactField.company => null,
    };
  }

  static ContactDraft _toDraft(Map<ContactField, String> texts) {
    String? optional(ContactField field) {
      final text = texts[field]!.trim();
      return text.isEmpty ? null : text;
    }

    return ContactDraft(
      firstName: texts[ContactField.firstName]!.trim(),
      lastName: optional(ContactField.lastName),
      email: optional(ContactField.email),
      phone: optional(ContactField.phone),
      city: optional(ContactField.city),
      company: optional(ContactField.company),
    );
  }
}

/// Creates a contact when [localId] is null, otherwise edits that contact.
class ContactFormNotifier extends AsyncNotifier<ContactFormState> {
  ContactFormNotifier(this.localId);

  final String? localId;

  @override
  FutureOr<ContactFormState> build() {
    final localId = this.localId;
    return localId == null ? ContactFormState.of(null) : _load(localId);
  }

  Future<ContactFormState> _load(String localId) async {
    final contact = await ref.read(getContactProvider)(localId);
    if (contact == null) throw const NotFoundFailure();
    return ContactFormState.of(contact);
  }

  void onChanged(ContactField field, String text) {
    final form = state.requireValue;
    state = AsyncData(form.copyWith(texts: {...form.texts, field: text}));
  }

  void onLeft(ContactField field) {
    final form = state.requireValue;
    state = AsyncData(
      form.copyWith(checkedFields: {...form.checkedFields, field}),
    );
  }

  /// Returns whether the form is done and can close. Throws a [Failure] if the
  /// contact could not be saved.
  Future<bool> submit() async {
    final form = state.value;
    if (form == null || form.isSubmitting) return false;

    final localId = this.localId;
    if (localId != null && !form.hasChanges) return true;

    if (form.firstInvalidField != null) {
      state = AsyncData(
        form.copyWith(checkedFields: ContactField.values.toSet()),
      );
      return false;
    }

    state = AsyncData(form.copyWith(isSubmitting: true));
    try {
      if (localId == null) {
        await ref.read(createContactProvider)(form.draft);
      } else {
        await ref.read(updateContactProvider)(localId, form.draft);
      }
      return true;
    } on Failure {
      if (ref.mounted) {
        state = AsyncData(state.requireValue.copyWith(isSubmitting: false));
      }
      rethrow;
    }
  }
}

/// Disposed with the screen, so the form starts fresh every time it opens.
final contactFormProvider = AsyncNotifierProvider.autoDispose
    .family<ContactFormNotifier, ContactFormState, String?>(
      ContactFormNotifier.new,
      // Riverpod retries by default, but a missing contact will not come back.
      retry: (_, _) => null,
    );
