import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/dio_exception_mapper.dart';
import '../../../../../core/network/dio_provider.dart';
import '../../../domain/entities/contact_draft.dart';
import '../../models/contact_draft_json.dart';
import '../../models/contact_dto.dart';

/// [total] is how many contacts the server has in all, not on this page.
typedef ContactsPage = ({List<ContactDto> contacts, int total});

/// Every method throws a [RemoteException] when the request fails.
abstract interface class ContactsRemoteDataSource {
  Future<ContactsPage> fetchPage({required int limit, required int skip});

  Future<ContactsPage> search(
    String query, {
    required int limit,
    required int skip,
    CancelToken? cancelToken,
  });

  Future<ContactDto> fetchById(int id);

  /// Returns the id the server gave the contact. dummyjson does not store it,
  /// and returns the same id for every create.
  Future<int> create(ContactDraft draft);

  Future<void> update(int id, ContactDraft draft);

  Future<void> delete(int id);
}

class DioContactsRemoteDataSource implements ContactsRemoteDataSource {
  DioContactsRemoteDataSource(this._dio);

  final Dio _dio;

  /// A full dummyjson user is large, so lists ask for only what we show.
  static const _listFields =
      'id,firstName,lastName,email,phone,image,address,company,birthDate,'
      'gender';

  @override
  Future<ContactsPage> fetchPage({required int limit, required int skip}) {
    return _send(
      () => _dio.get(
        '/users',
        queryParameters: {'limit': limit, 'skip': skip, 'select': _listFields},
      ),
      parse: _parsePage,
    );
  }

  @override
  Future<ContactsPage> search(
    String query, {
    required int limit,
    required int skip,
    CancelToken? cancelToken,
  }) {
    return _send(
      () => _dio.get(
        '/users/search',
        queryParameters: {
          'q': query,
          'limit': limit,
          'skip': skip,
          'select': _listFields,
        },
        cancelToken: cancelToken,
      ),
      parse: _parsePage,
    );
  }

  @override
  Future<ContactDto> fetchById(int id) {
    return _send(
      () => _dio.get('/users/$id'),
      parse: (body) => ContactDto.fromJson(body as Map<String, dynamic>),
    );
  }

  @override
  Future<int> create(ContactDraft draft) {
    return _send(
      () => _dio.post('/users/add', data: draft.toJson()),
      parse: (body) => (body as Map<String, dynamic>)['id'] as int,
    );
  }

  @override
  Future<void> update(int id, ContactDraft draft) {
    return _send(
      () => _dio.put('/users/$id', data: draft.toJson()),
      parse: (_) {},
    );
  }

  @override
  Future<void> delete(int id) {
    return _send(() => _dio.delete('/users/$id'), parse: (_) {});
  }

  /// Runs a request so that only [RemoteException]s can leave this class.
  Future<T> _send<T>(
    Future<Response<Object?>> Function() request, {
    required T Function(Object? body) parse,
  }) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw mapDioException(e);
    }
    try {
      return parse(response.data);
    } catch (e) {
      // A 200 whose body is not what we expect, so the casts above failed.
      throw UnexpectedException(e);
    }
  }

  ContactsPage _parsePage(Object? body) {
    final json = body as Map<String, dynamic>;
    return (
      contacts: [
        for (final user in json['users'] as List<dynamic>)
          // Without an id a user cannot be matched to a local row, so skip it
          // and keep the rest of the page.
          if (user is Map<String, dynamic> && user['id'] is int)
            ContactDto.fromJson(user),
      ],
      total: json['total'] as int,
    );
  }
}

final contactsRemoteDataSourceProvider = Provider<ContactsRemoteDataSource>(
  (ref) => DioContactsRemoteDataSource(ref.watch(dioProvider)),
);
