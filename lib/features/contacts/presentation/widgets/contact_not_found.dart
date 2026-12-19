import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import 'status_message.dart';

/// Shown when a contact was deleted, or the id in the URL is wrong.
class ContactNotFound extends StatelessWidget {
  const ContactNotFound({super.key});

  @override
  Widget build(BuildContext context) {
    return StatusMessage(
      icon: Icons.person_off_outlined,
      text: 'Contact not found',
      actionLabel: 'Back',
      onAction: () => context.goNamed(Routes.list),
    );
  }
}
