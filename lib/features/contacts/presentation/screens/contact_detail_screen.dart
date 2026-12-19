import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/error/failures.dart';
import '../../contacts_di.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/sync_status.dart';
import '../failure_message.dart';
import '../providers/contact_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/contact_avatar.dart';
import '../widgets/contact_not_found.dart';
import '../widgets/optional_text.dart';
import '../widgets/status_message.dart';
import '../widgets/sync_status_badge.dart';

class ContactDetailScreen extends ConsumerStatefulWidget {
  const ContactDetailScreen({super.key, required this.localId});

  final String localId;

  @override
  ConsumerState<ContactDetailScreen> createState() =>
      _ContactDetailScreenState();
}

class _ContactDetailScreenState extends ConsumerState<ContactDetailScreen> {
  /// Set once the user confirms, and shown until this screen has closed.
  /// Without it, "Contact not found" would flash on the way out.
  Contact? _deleting;

  Future<void> _delete(Contact contact) async {
    final name = contact.fullName;
    final confirmed = await showConfirmDialog(
      context,
      title: name.isEmpty ? 'Delete this contact?' : 'Delete $name?',
      message: "This can't be undone.",
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
    );
    if (!confirmed || !mounted) return;

    setState(() => _deleting = contact);
    try {
      await ref.read(deleteContactProvider)(contact.localId);
      if (mounted) context.goNamed(Routes.list);
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() => _deleting = null);
      showFailure(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(contactProvider(widget.localId));
    final contact = _deleting ?? saved.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact'),
        actions: [
          if (contact != null) ...[
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined),
              onPressed: _deleting != null
                  ? null
                  : () => context.goNamed(
                      Routes.edit,
                      pathParameters: {'id': contact.localId},
                    ),
            ),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleting != null ? null : () => _delete(contact),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: contact != null
            ? _Details(contact: contact)
            : saved.hasValue
            ? const ContactNotFound()
            : saved.hasError
            ? StatusMessage(
                icon: Icons.error_outline,
                text: failureMessage(CacheFailure(saved.error)),
              )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final birthDate = contact.birthDate;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 24),
      children: [
        Center(child: ContactAvatar(contact: contact, radius: 48)),
        Padding(
          padding: const EdgeInsets.all(16),
          child: OptionalText(
            contact.fullName,
            missing: 'No name',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        _SyncStatusRow(status: contact.syncStatus),
        const Divider(),
        _Field(Icons.email_outlined, 'Email', contact.email),
        _Field(Icons.phone_outlined, 'Phone', contact.phone),
        _Field(Icons.location_city_outlined, 'City', contact.city),
        _Field(Icons.business_outlined, 'Company', contact.company),
        _Field(
          Icons.cake_outlined,
          'Birth date',
          birthDate == null
              ? null
              : MaterialLocalizations.of(context).formatShortDate(birthDate),
        ),
        _Field(Icons.person_outline, 'Gender', contact.gender),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    // Merged, so a screen reader says the value together with its label.
    return MergeSemantics(
      child: ListTile(
        leading: Icon(icon),
        title: OptionalText(value, missing: 'Not set'),
        subtitle: Text(label),
      ),
    );
  }
}

class _SyncStatusRow extends ConsumerWidget {
  const _SyncStatusRow({required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      // Hidden from screen readers, as the text next to it says the same.
      leading: ExcludeSemantics(child: SyncStatusBadge(status: status)),
      title: Text(switch (status) {
        SyncStatus.synced => 'Synced',
        SyncStatus.pending => 'Waiting to sync',
        SyncStatus.failed =>
          'Sync failed — will retry when you edit or tap Retry',
      }),
      trailing: status == SyncStatus.failed
          ? TextButton(
              onPressed: () => ref.read(retryFailedProvider)(),
              child: const Text('Retry'),
            )
          : null,
    );
  }
}
