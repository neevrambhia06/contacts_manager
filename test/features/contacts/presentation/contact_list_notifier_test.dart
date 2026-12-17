import 'dart:async';

import 'package:contacts_manager/core/error/failures.dart';
import 'package:contacts_manager/core/network/connectivity_service.dart';
import 'package:contacts_manager/features/contacts/data/repositories/contacts_repository_impl.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/contact_list_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_contacts_repository.dart';

void main() {
  late FakeContactsRepository repository;
  late StreamController<bool> online;
  late ProviderContainer container;
  late List<ContactListState> states;

  setUp(() {
    repository = FakeContactsRepository();
    online = StreamController<bool>();
    addTearDown(online.close);
  });

  /// Opens the list and lets it do everything it can without more input.
  Future<void> open() async {
    states = [];
    container = ProviderContainer.test(
      overrides: [
        contactsRepositoryProvider.overrideWithValue(repository),
        isOnlineProvider.overrideWith((ref) => online.stream),
      ],
    );
    container.listen(contactListProvider, (_, next) => states.add(next));
    await pumpEventQueue();
  }

  ContactListState state() => container.read(contactListProvider);
  ContactListNotifier notifier() =>
      container.read(contactListProvider.notifier);

  test('first run: loading, then the first page', () async {
    final response = Completer<bool>();
    repository.onLoadNextPage = () => response.future;

    await open();
    expect(state().isLoading, isTrue);
    expect(state().contacts, isEmpty);

    repository.savePage(1, 20);
    response.complete(true);
    await pumpEventQueue();
    expect(state().isLoading, isFalse);
    expect(state().contacts, hasLength(20));
    expect(state().hasMore, isTrue);
  });

  test('does not look empty for a moment when the page arrives', () async {
    repository.onLoadNextPage = () async {
      repository.savePage(1, 20);
      return true;
    };

    await open();

    expect(state().contacts, hasLength(20));
    expect(states.where((s) => !s.isLoading && s.contacts.isEmpty), isEmpty);
  });

  test('a server without contacts: empty', () async {
    await open();

    expect(state(), const ContactListState(isLoading: false, hasMore: false));
  });

  test('first run offline: a failure, then loads once online', () async {
    repository.onLoadNextPage = () async => throw const NetworkFailure();
    await open();
    expect(state().isLoading, isFalse);
    expect(state().failure, isA<NetworkFailure>());
    expect(state().contacts, isEmpty);

    repository.onLoadNextPage = () async {
      repository.savePage(1, 20);
      return true;
    };
    online.add(true);
    await pumpEventQueue();
    expect(state().failure, isNull);
    expect(state().contacts, hasLength(20));
  });

  test('loadMore shows saved contacts before asking the server', () async {
    repository.savePage(1, 60);
    await open();
    expect(state().contacts, hasLength(20));

    notifier().loadMore();
    await pumpEventQueue();
    expect(state().contacts, hasLength(40));
    expect(repository.loadCalls, 0);
  });

  test('loadMore asks the server when the saved ones run out', () async {
    repository.savePage(1, 20);
    await open();

    repository.onLoadNextPage = () async {
      repository.savePage(21, 40);
      return false;
    };
    notifier().loadMore();
    await pumpEventQueue();
    expect(state().contacts, hasLength(40));
    expect(state().hasMore, isFalse);
  });

  test('a failed loadMore keeps the contacts until retry', () async {
    repository.savePage(1, 20);
    await open();

    repository.onLoadNextPage = () async => throw const TimeoutFailure();
    notifier().loadMore();
    await pumpEventQueue();
    expect(state().contacts, hasLength(20));
    expect(state().failure, isA<TimeoutFailure>());

    // More scrolling does not repeat a request that just failed.
    notifier().loadMore();
    await pumpEventQueue();
    expect(repository.loadCalls, 1);

    repository.onLoadNextPage = () async {
      repository.savePage(21, 40);
      return true;
    };
    notifier().retry();
    await pumpEventQueue();
    expect(state().contacts, hasLength(40));
    expect(state().failure, isNull);
  });

  test('nothing is loaded twice at the same time', () async {
    final response = Completer<bool>();
    repository.onLoadNextPage = () => response.future;
    await open();

    notifier()
      ..loadMore()
      ..retry();
    await pumpEventQueue();

    expect(repository.loadCalls, 1);
  });

  test('contacts added after the last page can still be reached', () async {
    repository.savePage(1, 19);
    await open();
    expect(state().hasMore, isFalse);

    repository.savePage(20, 25);
    await pumpEventQueue();
    expect(state().contacts, hasLength(20));

    notifier().loadMore();
    await pumpEventQueue();
    expect(state().contacts, hasLength(25));
  });

  test('refresh returns the failure and leaves the list alone', () async {
    repository.savePage(1, 20);
    await open();

    repository.onRefresh = () async => throw const NetworkFailure();
    expect(await notifier().refresh(), isA<NetworkFailure>());
    expect(state().contacts, hasLength(20));
    expect(state().failure, isNull);

    repository.onRefresh = () async {};
    expect(await notifier().refresh(), isNull);
  });
}
