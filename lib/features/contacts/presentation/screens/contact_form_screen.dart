import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/error/failures.dart';
import '../failure_message.dart';
import '../providers/contact_form_notifier.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/contact_not_found.dart';
import '../widgets/status_message.dart';

/// Creates a contact when [localId] is null, otherwise edits that contact.
class ContactFormScreen extends ConsumerStatefulWidget {
  const ContactFormScreen({super.key, this.localId});

  final String? localId;

  @override
  ConsumerState<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends ConsumerState<ContactFormScreen> {
  final _focusNodes = {
    for (final field in ContactField.values) field: FocusNode(),
  };

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final provider = contactFormProvider(widget.localId);
    try {
      final isDone = await ref.read(provider.notifier).submit();
      if (!mounted) return;
      if (isDone) return _close();
      // Also scrolls to the field, whose error may be off the screen.
      final invalid = ref.read(provider).value?.firstInvalidField;
      _focusNodes[invalid]?.requestFocus();
    } on Failure catch (failure) {
      if (mounted) showFailure(context, failure);
    }
  }

  Future<void> _confirmDiscard() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Discard changes?',
      message: 'What you entered will be lost.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
    );
    if (confirmed && mounted) _close();
  }

  // Not `pop`: going to a fixed place is harmless if it happens twice.
  void _close() {
    final localId = widget.localId;
    if (localId == null) {
      context.goNamed(Routes.list);
    } else {
      context.goNamed(Routes.detail, pathParameters: {'id': localId});
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contactFormProvider(widget.localId));
    final form = state.value;
    final isSubmitting = form?.isSubmitting ?? false;

    return PopScope(
      canPop: form == null || (!form.hasChanges && !isSubmitting),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !isSubmitting) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.localId == null ? 'New contact' : 'Edit contact'),
          actions: [
            if (form != null)
              TextButton(
                onPressed: isSubmitting ? null : _save,
                child: isSubmitting
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: 'Saving',
                        ),
                      )
                    : const Text('Save'),
              ),
          ],
        ),
        body: SafeArea(
          child: form != null
              ? _buildFields(form)
              : switch (state.error) {
                  null => const Center(child: CircularProgressIndicator()),
                  NotFoundFailure() => const ContactNotFound(),
                  final error => StatusMessage(
                    icon: Icons.error_outline,
                    text: failureMessage(
                      error is Failure ? error : UnknownFailure(error),
                    ),
                  ),
                },
        ),
      ),
    );
  }

  Widget _buildFields(ContactFormState form) {
    // Not a ListView: it drops fields that scroll out of view, and then they
    // cannot be focused.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        children: [
          _buildField(
            form,
            ContactField.firstName,
            'First name',
            capitalization: TextCapitalization.words,
          ),
          _buildField(
            form,
            ContactField.lastName,
            'Last name (optional)',
            capitalization: TextCapitalization.words,
          ),
          _buildField(
            form,
            ContactField.email,
            'Email',
            keyboardType: TextInputType.emailAddress,
          ),
          _buildField(
            form,
            ContactField.phone,
            'Phone',
            keyboardType: TextInputType.phone,
          ),
          _buildField(
            form,
            ContactField.city,
            'City (optional)',
            capitalization: TextCapitalization.words,
          ),
          _buildField(
            form,
            ContactField.company,
            'Company (optional)',
            capitalization: TextCapitalization.words,
          ),
        ],
      ),
    );
  }

  Widget _buildField(
    ContactFormState form,
    ContactField field,
    String label, {
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    final notifier = ref.read(contactFormProvider(widget.localId).notifier);
    final isLast = field == ContactField.values.last;
    // Only listens. The text field inside is what gets the focus.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (hasFocus) {
        if (!hasFocus) notifier.onLeft(field);
      },
      child: TextFormField(
        initialValue: form.initialTexts[field],
        focusNode: _focusNodes[field],
        onChanged: (text) => notifier.onChanged(field, text),
        onFieldSubmitted: isLast ? (_) => _save() : null,
        textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
        keyboardType: keyboardType,
        textCapitalization: capitalization,
        autocorrect: false,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          errorText: form.errorFor(field),
          errorMaxLines: 3,
        ),
      ),
    );
  }
}
