import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/sync_status.dart';
import 'contact_avatar.dart';
import 'optional_text.dart';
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
      title: OptionalText(contact.fullName, missing: 'No name', maxLines: 1),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OptionalText(contact.email, missing: 'No email', maxLines: 1),
          OptionalText(contact.phone, missing: 'No phone number', maxLines: 1),
        ],
      ),
      trailing: contact.syncStatus == SyncStatus.synced
          ? null
          : SyncStatusBadge(status: contact.syncStatus),
    );
  }
}
