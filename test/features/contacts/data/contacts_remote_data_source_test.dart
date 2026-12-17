import 'dart:convert';
import 'dart:typed_data';

import 'package:contacts_manager/core/error/exceptions.dart';
import 'package:contacts_manager/features/contacts/data/datasources/remote/contacts_remote_data_source.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact_draft.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with [body], and remembers the last request.
class FakeAdapter implements HttpClientAdapter {
  Object? body;
  int status = 200;
  late RequestOptions lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeAdapter adapter;
  late ContactsRemoteDataSource dataSource;

  setUp(() {
    adapter = FakeAdapter();
    dataSource = DioContactsRemoteDataSource(
      Dio(BaseOptions(baseUrl: 'https://example.com'))
        ..httpClientAdapter = adapter,
    );
  });

  test('fetchPage asks for one page of selected fields', () async {
    adapter.body = {
      'users': [
        {'id': 21, 'firstName': 'Ava'},
      ],
      'total': 208,
    };

    final page = await dataSource.fetchPage(limit: 20, skip: 20);

    expect(page.total, 208);
    expect(page.contacts.single.id, 21);
    expect(adapter.lastRequest.path, '/users');
    expect(
      adapter.lastRequest.queryParameters,
      containsPair('select', contains('firstName')),
    );
    expect(adapter.lastRequest.queryParameters, containsPair('limit', 20));
    expect(adapter.lastRequest.queryParameters, containsPair('skip', 20));
  });

  test('a user without an id is skipped, not the whole page', () async {
    adapter.body = {
      'users': [
        {'firstName': 'No id'},
        {'id': 2, 'firstName': 'Ok'},
      ],
      'total': 2,
    };

    final page = await dataSource.fetchPage(limit: 20, skip: 0);

    expect(page.contacts.single.firstName, 'Ok');
  });

  test('search sends the query, and stops when cancelled', () async {
    adapter.body = {'users': <Object>[], 'total': 0};

    await dataSource.search('a&b', limit: 20, skip: 0);
    expect(adapter.lastRequest.path, '/users/search');
    expect(adapter.lastRequest.uri.queryParameters, containsPair('q', 'a&b'));

    await expectLater(
      dataSource.search(
        'a',
        limit: 20,
        skip: 0,
        cancelToken: CancelToken()..cancel(),
      ),
      throwsA(isA<RequestCancelledException>()),
    );
  });

  test('fetchById reads one user', () async {
    adapter.body = {'id': 7, 'firstName': 'Ava'};

    expect((await dataSource.fetchById(7)).firstName, 'Ava');
    expect(adapter.lastRequest.path, '/users/7');
  });

  test('create posts the draft in API shape and returns the new id', () async {
    adapter
      ..body = {'id': 209}
      ..status = 201;

    final id = await dataSource.create(
      const ContactDraft(firstName: 'Ava', city: 'Pune', company: 'Acme'),
    );

    expect(id, 209);
    expect(adapter.lastRequest.method, 'POST');
    expect(adapter.lastRequest.path, '/users/add');
    expect(adapter.lastRequest.data, {
      'firstName': 'Ava',
      'lastName': null,
      'email': null,
      'phone': null,
      'address': {'city': 'Pune'},
      'company': {'name': 'Acme'},
    });
  });

  test('update and delete call the contact by id', () async {
    await dataSource.update(5, const ContactDraft(firstName: 'Ava'));
    expect(adapter.lastRequest.method, 'PUT');
    expect(adapter.lastRequest.path, '/users/5');

    await dataSource.delete(5);
    expect(adapter.lastRequest.method, 'DELETE');
    expect(adapter.lastRequest.path, '/users/5');
  });

  test('a 404 is thrown as NotFoundException', () {
    adapter
      ..body = {'message': "User with id '209' not found"}
      ..status = 404;

    expect(dataSource.delete(209), throwsA(isA<NotFoundException>()));
  });

  test('a 200 with an unexpected body is thrown as UnexpectedException', () {
    adapter.body = '<html>Log in to Wi-Fi</html>';

    expect(
      dataSource.fetchPage(limit: 20, skip: 0),
      throwsA(isA<UnexpectedException>()),
    );
  });
}
