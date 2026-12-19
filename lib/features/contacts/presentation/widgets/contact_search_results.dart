import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/contact_search_notifier.dart';
import 'contact_tile.dart';
import 'status_message.dart';

class ContactSearchResults extends ConsumerWidget {
  const ContactSearchResults({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(contactSearchProvider);
    final theme = Theme.of(context);
    return Column(
      children: [
        // Always takes its space, so the results do not jump.
        SizedBox(
          height: 4,
          child: state.isSearching
              ? const LinearProgressIndicator(semanticsLabel: 'Searching')
              : null,
        ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              // Scrolls with the results, as the keyboard can leave room for
              // little else.
              if (state.isOffline)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      'Offline results',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ),
                ),
              if (state.contacts.isEmpty && !state.isSearching)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: StatusMessage(
                    icon: Icons.search_off,
                    text: 'No contacts match "${state.query}"',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: 88),
                  sliver: SliverList.builder(
                    itemCount: state.contacts.length,
                    itemBuilder: (_, index) => ContactTile(
                      key: ValueKey(state.contacts[index].localId),
                      contact: state.contacts[index],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
