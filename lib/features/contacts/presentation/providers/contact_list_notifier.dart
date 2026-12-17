import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../contacts_di.dart';
import '../../domain/entities/contact.dart';

part 'contact_list_notifier.freezed.dart';

@freezed
abstract class ContactListState with _$ContactListState {
  const factory ContactListState({
    @Default([]) List<Contact> contacts,
    @Default(true) bool isLoading,

    /// Whether the server may have more pages.
    @Default(true) bool hasMore,

    /// Why the last page did not load. The contacts are still shown.
    Failure? failure,
  }) = _ContactListState;
}

/// Shows the saved contacts, a growing number of them as the user scrolls.
/// When the saved ones run out, it loads the next page from the server.
class ContactListNotifier extends Notifier<ContactListState> {
  static const _pageSize = 20;

  /// How many saved contacts to show.
  int _limit = _pageSize;
  StreamSubscription<List<Contact>>? _savedContacts;

  @override
  ContactListState build() {
    _limit = _pageSize;
    _watchSavedContacts();
    ref.onDispose(() => _savedContacts?.cancel());

    ref.listen(isOnlineProvider, (_, isOnline) {
      if (isOnline.value == true && state.failure is NetworkFailure) retry();
    });

    // After build, because the state cannot be changed while it is built.
    Future.microtask(_load);
    return const ContactListState();
  }

  /// Called when the user gets near the end of the list. Does nothing if that
  /// cannot help: after a failure only [retry] tries again.
  void loadMore() {
    if (state.isLoading) return;
    if (state.contacts.length >= _limit) {
      _limit += _pageSize;
      _watchSavedContacts();
      _load();
    } else if (state.hasMore && state.failure == null) {
      _load();
    }
  }

  void retry() {
    if (!state.isLoading) _load();
  }

  /// Fetches page one again. Returns the failure, so the screen can show it
  /// without replacing the list.
  Future<Failure?> refresh() async {
    try {
      await ref.read(refreshContactsProvider)();
    } on Failure catch (failure) {
      return failure;
    }
    if (ref.mounted) state = state.copyWith(hasMore: true, failure: null);
    return null;
  }

  Future<void> _load() async {
    final loadNextPage = ref.read(loadNextPageProvider);
    final watchContacts = ref.read(watchContactsProvider);

    state = state.copyWith(isLoading: true, failure: null);

    try {
      var hasMore = state.hasMore;
      var contacts = await watchContacts(limit: _limit).first;
      if (contacts.length < _limit) {
        hasMore = await loadNextPage();
        // Read here and not left to the subscription, so that the new rows
        // arrive together with isLoading: false. Otherwise the screen would
        // briefly show "no contacts".
        contacts = await watchContacts(limit: _limit).first;
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        contacts: contacts,
        hasMore: hasMore,
        isLoading: false,
      );
    } on Exception catch (e) {
      if (ref.mounted) _showFailure(e);
    }
  }

  void _watchSavedContacts() {
    _savedContacts?.cancel();
    _savedContacts = ref
        .read(watchContactsProvider)(limit: _limit)
        .listen(
          (contacts) => state = state.copyWith(contacts: contacts),
          onError: _showFailure,
        );
  }

  void _showFailure(Object error) {
    state = state.copyWith(
      isLoading: false,
      failure: error is Failure ? error : UnknownFailure(error),
    );
  }
}

final contactListProvider =
    NotifierProvider<ContactListNotifier, ContactListState>(
      ContactListNotifier.new,
    );
