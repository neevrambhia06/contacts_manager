import 'dart:io';

import 'package:contacts_manager/core/error/exceptions.dart';
import 'package:contacts_manager/core/network/dio_exception_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final request = RequestOptions();

  RemoteException map(
    DioExceptionType type, {
    Object? error,
    int? status,
    String? retryAfter,
  }) {
    return mapDioException(
      DioException(
        requestOptions: request,
        type: type,
        error: error,
        response: status == null
            ? null
            : Response(
                requestOptions: request,
                statusCode: status,
                headers: Headers.fromMap({
                  if (retryAfter != null) 'retry-after': [retryAfter],
                }),
              ),
      ),
    );
  }

  // Every type is listed, so a new one added by dio fails the last test.
  final expected = <DioExceptionType, TypeMatcher<RemoteException>>{
    DioExceptionType.connectionTimeout: isA<RequestTimeoutException>(),
    DioExceptionType.sendTimeout: isA<RequestTimeoutException>(),
    DioExceptionType.receiveTimeout: isA<RequestTimeoutException>(),
    DioExceptionType.transformTimeout: isA<RequestTimeoutException>(),
    DioExceptionType.connectionError: isA<NoConnectionException>(),
    DioExceptionType.cancel: isA<RequestCancelledException>(),
    DioExceptionType.badCertificate: isA<UnexpectedException>(),
    DioExceptionType.badResponse: isA<UnexpectedException>(),
    DioExceptionType.unknown: isA<UnexpectedException>(),
  };

  for (final MapEntry(key: type, value: matcher) in expected.entries) {
    test('${type.name} without details', () => expect(map(type), matcher));
  }

  test('covers every dio exception type', () {
    expect(expected.keys, unorderedEquals(DioExceptionType.values));
  });

  test('404 is NotFoundException', () {
    expect(
      map(DioExceptionType.badResponse, status: 404),
      isA<NotFoundException>(),
    );
  });

  for (final status in [400, 429, 499]) {
    test('$status is ClientException with the status', () {
      expect(
        map(DioExceptionType.badResponse, status: status),
        isA<ClientException>().having((e) => e.statusCode, 'status', status),
      );
    });
  }

  group('Retry-After', () {
    Duration? parse(String? header) {
      final exception = map(
        DioExceptionType.badResponse,
        status: 429,
        retryAfter: header,
      );
      return (exception as ClientException).retryAfter;
    }

    test('can be a number of seconds', () {
      expect(parse('30'), const Duration(seconds: 30));
    });

    test('can be a date', () {
      final date = DateTime.now().add(const Duration(minutes: 2));
      expect(parse(HttpDate.format(date))!.inSeconds, closeTo(119, 2));
    });

    test('is null when missing or invalid', () {
      expect(parse(null), isNull);
      expect(parse('soon'), isNull);
    });
  });

  test('only 408 and 429 are retryable', () {
    expect(const ClientException(408).isRetryable, isTrue);
    expect(const ClientException(429).isRetryable, isTrue);
    expect(const ClientException(400).isRetryable, isFalse);
  });

  for (final status in [500, 503]) {
    test('$status is ServerException with the status', () {
      expect(
        map(DioExceptionType.badResponse, status: status),
        isA<ServerException>().having((e) => e.statusCode, 'status', status),
      );
    });
  }

  test('a connection dropped mid-response is NoConnectionException', () {
    expect(
      map(
        DioExceptionType.unknown,
        error: const HttpException('Connection closed while receiving data'),
      ),
      isA<NoConnectionException>(),
    );
  });
}
