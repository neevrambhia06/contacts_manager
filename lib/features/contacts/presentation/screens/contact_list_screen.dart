import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../widgets/contact_list_view.dart';
import '../widgets/sync_banner.dart';

class ContactListScreen extends StatelessWidget {
  const ContactListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contacts')),
      body: const SafeArea(
        child: Column(
          children: [
            SyncBanner(),
            Expanded(child: ContactListView()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add contact',
        onPressed: () => context.goNamed(Routes.newContact),
        child: const Icon(Icons.add),
      ),
    );
  }
}
