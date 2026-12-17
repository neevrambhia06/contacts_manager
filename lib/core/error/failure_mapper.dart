import 'exceptions.dart';
import 'failures.dart';

extension RemoteExceptionToFailure on RemoteException {
  Failure toFailure() => switch (this) {
    RequestTimeoutException() => const TimeoutFailure(),
    NoConnectionException() => const NetworkFailure(),
    NotFoundException() => const NotFoundFailure(),
    ClientException(:final statusCode) ||
    ServerException(:final statusCode) => ServerFailure(statusCode),
    RequestCancelledException() ||
    UnexpectedException() => UnknownFailure(this),
  };
}
