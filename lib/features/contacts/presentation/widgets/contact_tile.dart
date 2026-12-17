import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/sync_status.dart';
import 'contact_avatar.dart';
import 'sync_status_badge.dart';

/// One contact in a list. Opens the contact when tapped.
class ContactTile extends StatelessWidget {
  const ContactTile({super.key, required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    // ListTile already gives the texts the width left between the avatar and
    // the badge, so a long one is cut off and cannot overflow.
    return ListTile(
      onTap: () => context.goNamed(
        Routes.detail,
        pathParameters: {'id': contact.localId},
      ),
      leading: ContactAvatar(contact: contact),
      title: _OneLine(contact.fullName, missing: 'No name'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OneLine(contact.email, missing: 'No email'),
          _OneLine(contact.phone, missing: 'No phone number'),
        ],
      ),
      trailing: contact.syncStatus == SyncStatus.synced
          ? null
          : SyncStatusBadge(status: contact.syncStatus),
    );
  }
}

class _OneLine extends StatelessWidget {
  const _OneLine(this.text, {required this.missing});

  final String? text;

  /// What a screen reader says instead of the dash.
  final String missing;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    if (text == null || text.isEmpty) {
      return Text(
        '—',
        semanticsLabel: missing,
        style: TextStyle(color: Theme.of(context).colorScheme.outline),
      );
    }
    return Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
  }
}
