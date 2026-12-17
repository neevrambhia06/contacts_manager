import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/network/connectivity_service.dart';
import '../../../../core/utils/debouncer.dart';
import '../../contacts_di.dart';
import '../../domain/entities/contact.dart';

part 'contact_search_notifier.freezed.dart';

@freezed
abstract class ContactSearchState with _$ContactSearchState {
  const factory ContactSearchState({
    /// Empty when the user is not searching.
    @Default('') String query,
    @Default([]) List<Contact> contacts,
    @Default(false) bool isSearching,

    /// The server could not be asked, so only saved contacts were searched.
    @Default(false) bool isOffline,
  }) = _ContactSearchState;
}

/// Always shows matches from the local database, so contacts created or edited
/// here are found too. The server only adds matches to that database.
class ContactSearchNotifier extends Notifier<ContactSearchState> {
  final _debouncer = Debouncer(const Duration(milliseconds: 350));
  StreamSubscription<List<Contact>>? _savedMatches;

  /// Goes up with every search, to recognise answers to an older one.
  int _latestRequestId = 0;

  @override
  ContactSearchState build() {
    ref.onDispose(() {
      _debouncer.cancel();
      _savedMatches?.cancel();
    });
    ref.listen(isOnlineProvider, (_, isOnline) {
      if (isOnline.value == true && state.isOffline) _search(state.query);
    });
    return const ContactSearchState();
  }

  void onQueryChanged(String text) {
    final query = text.trim();
    if (query.isEmpty) {
      _stopSearching();
    } else {
      _debouncer.run(() => _search(query));
    }
  }

  void _stopSearching() {
    _debouncer.cancel();
    _savedMatches?.cancel();
    _latestRequestId++;
    // A blank search sends nothing, but cancels the one that is running.
    ref.read(searchRemoteProvider)('');
    state = const ContactSearchState();
  }

  Future<void> _search(String query) async {
    final requestId = ++_latestRequestId;
    final watchSearch = ref.read(watchSearchProvider);
    state = state.copyWith(query: query, isSearching: true);

    _savedMatches?.cancel();
    _savedMatches = watchSearch(query)
        .listen((contacts) => state = state.copyWith(contacts: contacts));

    // This also cancels the previous request. The id is still needed, because
    // that request may have been answered just before it could be cancelled.
    final failure = await ref.read(searchRemoteProvider)(query);
    // Read here so that new matches arrive together with isSearching: false.
    final contacts = await watchSearch(query).first;
    if (!ref.mounted || requestId != _latestRequestId) return;
    state = state.copyWith(
      contacts: contacts,
      isSearching: false,
      isOffline: failure != null,
    );
  }
}

final contactSearchProvider =
    NotifierProvider<ContactSearchNotifier, ContactSearchState>(
      ContactSearchNotifier.new,
    );
