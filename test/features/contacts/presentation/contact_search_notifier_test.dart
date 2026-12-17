import 'dart:async';

import 'package:contacts_manager/core/error/failures.dart';
import 'package:contacts_manager/core/network/connectivity_service.dart';
import 'package:contacts_manager/features/contacts/data/repositories/contacts_repository_impl.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/contact_search_notifier.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_contacts_repository.dart';

void main() {
  const debounce = Duration(milliseconds: 350);
  late FakeContactsRepository repository;
  late List<String> requests;
  late ProviderContainer container;
  late StreamController<bool> online;

  /// Runs [body] with a fake clock and a search that is ready to use.
  void searchTest(String description, void Function(FakeAsync async) body) {
    test(description, () {
      fakeAsync((async) {
        requests = [];
        online = StreamController<bool>();
        repository = FakeContactsRepository()
          ..save([
            testContact(1, firstName: 'Ava'),
            testContact(2, firstName: 'Abel'),
          ])
          ..onSearchRemote = (query) async {
            requests.add(query);
            return null;
          };
        container = ProviderContainer(
          overrides: [
            contactsRepositoryProvider.overrideWithValue(repository),
            isOnlineProvider.overrideWith((ref) => online.stream),
          ],
        );
        container.listen(contactSearchProvider, (_, _) {});
        body(async);
        container.dispose();
        async.flushMicrotasks();
      });
    });
  }

  ContactSearchState state() => container.read(contactSearchProvider);
  void type(String text) =>
      container.read(contactSearchProvider.notifier).onQueryChanged(text);
  List<String> names() => [for (final c in state().contacts) c.firstName];

  searchTest('typing quickly sends one request, for the final text', (async) {
    type('a');
    async.elapse(const Duration(milliseconds: 100));
    type('av');
    async.elapse(const Duration(milliseconds: 100));
    type(' ava ');
    async.elapse(debounce);

    expect(requests, ['ava']);
    expect(names(), ['Ava']);
    expect(state().isSearching, isFalse);
    expect(state().isOffline, isFalse);
  });

  searchTest('shows saved matches while waiting, then adds new ones', (async) {
    final response = Completer<Failure?>();
    repository.onSearchRemote = (_) => response.future;

    type('a');
    async.elapse(debounce);
    expect(names(), ['Ava', 'Abel']);
    expect(state().isSearching, isTrue);

    repository.save([testContact(90, firstName: 'Alma')]);
    response.complete(null);
    async.flushMicrotasks();
    expect(names(), ['Ava', 'Abel', 'Alma']);
    expect(state().isSearching, isFalse);
  });

  searchTest('an older response that arrives last is ignored', (async) {
    final responses = {'a': Completer<Failure?>(), 'ab': Completer<Failure?>()};
    repository.onSearchRemote = (query) => responses[query]!.future;

    type('a');
    async.elapse(debounce);
    type('ab');
    async.elapse(debounce);

    responses['ab']!.complete(null);
    async.flushMicrotasks();
    final afterLatest = state();
    expect(afterLatest.query, 'ab');
    expect(names(), ['Abel']);

    responses['a']!.complete(const NetworkFailure());
    async.flushMicrotasks();
    expect(state(), afterLatest);
  });

  searchTest('an older response does not end the search for the newer', (
    async,
  ) {
    final responses = {'a': Completer<Failure?>(), 'ab': Completer<Failure?>()};
    repository.onSearchRemote = (query) => responses[query]!.future;

    type('a');
    async.elapse(debounce);
    type('ab');
    async.elapse(debounce);
    responses['a']!.complete(null);
    async.flushMicrotasks();

    expect(state().isSearching, isTrue);
    expect(names(), ['Abel']);
  });

  searchTest('offline: saved matches and a hint, until back online', (async) {
    repository.onSearchRemote = (_) async => const NetworkFailure();
    type('ava');
    async.elapse(debounce);
    expect(names(), ['Ava']);
    expect(state().isOffline, isTrue);

    repository.onSearchRemote = (_) async => null;
    online.add(true);
    async.flushMicrotasks();
    expect(state().isOffline, isFalse);
  });

  searchTest('clearing the text stops searching at once', (async) {
    final response = Completer<Failure?>();
    repository.onSearchRemote = (query) async {
      requests.add(query);
      return query.isEmpty ? null : response.future;
    };
    type('ava');
    async.elapse(debounce);
    type('avab');
    type('');
    expect(state(), const ContactSearchState());

    // Neither the waiting text nor the running request brings it back.
    async.elapse(const Duration(seconds: 1));
    response.complete(const NetworkFailure());
    async.flushMicrotasks();
    expect(state(), const ContactSearchState());
    expect(requests, ['ava', '']);
  });
}
