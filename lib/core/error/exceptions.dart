/// What a data source throws when a request fails.
///
/// These describe what happened on the wire. The repository turns them into
/// the `Failure`s the rest of the app knows about.
sealed class RemoteException implements Exception {
  const RemoteException();

  /// Saved as `lastError` in the sync queue.
  @override
  String toString() => '$runtimeType';
}

/// Not called TimeoutException because dart:async already has one.
final class RequestTimeoutException extends RemoteException {
  const RequestTimeoutException();
}

final class NoConnectionException extends RemoteException {
  const NoConnectionException();
}

/// We cancelled the request ourselves, so this is never shown to the user.
final class RequestCancelledException extends RemoteException {
  const RequestCancelledException();
}

final class NotFoundException extends RemoteException {
  const NotFoundException();
}

/// Any 4xx except 404.
final class ClientException extends RemoteException {
  const ClientException(this.statusCode, {this.retryAfter});

  final int statusCode;

  /// How long the server asked us to wait, if it did.
  final Duration? retryAfter;

  /// True for 408 (request timeout) and 429 (too many requests), which are
  /// about timing. Any other 4xx would be rejected again.
  bool get isRetryable => statusCode == 408 || statusCode == 429;

  @override
  String toString() => 'ClientException($statusCode)';
}

/// A 5xx. Retrying later may help.
final class ServerException extends RemoteException {
  const ServerException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'ServerException($statusCode)';
}

/// Anything else, such as a bad certificate or a body that is not the JSON we
/// expect (for example a Wi-Fi login page answering with HTML).
final class UnexpectedException extends RemoteException {
  const UnexpectedException(this.cause);

  final Object? cause;

  @override
  String toString() => 'UnexpectedException($cause)';
}
