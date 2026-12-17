import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/connectivity_service.dart';
import '../failure_message.dart';
import '../providers/contact_list_notifier.dart';
import 'contact_list_skeleton.dart';
import 'contact_tile.dart';
import 'status_message.dart';

/// The list of contacts, or what to show when there is none.
class ContactListView extends ConsumerStatefulWidget {
  const ContactListView({super.key});

  @override
  ConsumerState<ContactListView> createState() => _ContactListViewState();
}

class _ContactListViewState extends ConsumerState<ContactListView> {
  /// How close to the end, in pixels, the next page starts to load.
  static const _loadMoreDistance = 300;

  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadMoreIfNearEnd);
    _checkAfterLayout();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _loadMoreIfNearEnd() {
    // Without clients there is no list on screen, because it is empty.
    final isNearEnd =
        !_scroll.hasClients || _scroll.position.extentAfter < _loadMoreDistance;
    if (isNearEnd) ref.read(contactListProvider.notifier).loadMore();
  }

  /// Scrolling alone is not enough: one page may not fill a tall screen, and
  /// then there is nothing to scroll.
  void _checkAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadMoreIfNearEnd();
    });
  }

  Future<void> _refresh() async {
    final failure = await ref.read(contactListProvider.notifier).refresh();
    if (failure == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failureMessage(failure))));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(contactListProvider, (_, _) => _checkAfterLayout());
    final state = ref.watch(contactListProvider);

    if (state.contacts.isEmpty) return _buildEmpty(state);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        key: const PageStorageKey('contacts'),
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        // Leaves room to scroll the last contact out from under the button.
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: state.contacts.length + 1,
        itemBuilder: (context, index) {
          if (index == state.contacts.length) return _Footer(state: state);
          final contact = state.contacts[index];
          return ContactTile(
            key: ValueKey(contact.localId),
            contact: contact,
            onTap: () => context.goNamed(
              Routes.detail,
              pathParameters: {'id': contact.localId},
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty(ContactListState state) {
    if (state.isLoading) return const ContactListSkeleton();
    final retry = ref.read(contactListProvider.notifier).retry;
    return switch (state.failure) {
      null => StatusMessage(
        icon: Icons.people_outline,
        text: 'No contacts yet',
        actionLabel: 'Add contact',
        onAction: () => context.goNamed(Routes.newContact),
      ),
      NetworkFailure() => StatusMessage(
        icon: Icons.cloud_off,
        text: "You're offline. Connect to load contacts",
        actionLabel: 'Retry',
        onAction: retry,
      ),
      final failure => StatusMessage(
        icon: Icons.error_outline,
        text: failureMessage(failure),
        actionLabel: 'Retry',
        onAction: retry,
      ),
    };
  }
}

/// The last row: says what is happening with the next page.
class _Footer extends ConsumerWidget {
  const _Footer({required this.state});

  final ContactListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider).value ?? true;
    final Widget content;

    if (state.isLoading) {
      content = const CircularProgressIndicator(
        semanticsLabel: 'Loading more contacts',
      );
    } else if (state.failure == null) {
      return const SizedBox.shrink();
    } else if (state.failure is NetworkFailure && !isOnline) {
      // No retry button: it loads by itself once the device is online.
      content = const Text(
        "You're offline — showing saved contacts",
        textAlign: TextAlign.center,
      );
    } else {
      content = Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text("Couldn't load more"),
          TextButton(
            onPressed: ref.read(contactListProvider.notifier).retry,
            child: const Text('Retry'),
          ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: content),
    );
  }
}
