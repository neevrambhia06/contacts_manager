import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../providers/contact_search_notifier.dart';
import '../widgets/contact_list_view.dart';
import '../widgets/contact_search_field.dart';
import '../widgets/contact_search_results.dart';
import '../widgets/sync_banner.dart';

class ContactListScreen extends ConsumerWidget {
  const ContactListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSearching = ref.watch(
      contactSearchProvider.select((state) => state.query.isNotEmpty),
    );
    return Scaffold(
      appBar: AppBar(title: const ContactSearchField()),
      body: SafeArea(
        child: Column(
          children: [
            const SyncBanner(),
            Expanded(
              child: isSearching
                  ? const ContactSearchResults()
                  : const ContactListView(),
            ),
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
