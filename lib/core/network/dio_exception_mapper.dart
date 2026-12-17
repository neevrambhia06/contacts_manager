import 'dart:io';

import 'package:dio/dio.dart';

import '../error/exceptions.dart';

RemoteException mapDioException(DioException e) {
  return switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => const RequestTimeoutException(),
    DioExceptionType.connectionError => const NoConnectionException(),
    DioExceptionType.cancel => const RequestCancelledException(),
    DioExceptionType.badResponse => _mapStatus(e),
    // Dio reports a connection that drops while the body is downloading as
    // "unknown", with the underlying IO error attached.
    DioExceptionType.unknown when e.error is IOException =>
      const NoConnectionException(),
    DioExceptionType.unknown ||
    DioExceptionType.badCertificate => UnexpectedException(e),
  };
}

RemoteException _mapStatus(DioException e) {
  return switch (e.response?.statusCode) {
    404 => const NotFoundException(),
    final int code when code >= 400 && code < 500 => ClientException(code),
    final int code when code >= 500 => ServerException(code),
    _ => UnexpectedException(e),
  };
}
