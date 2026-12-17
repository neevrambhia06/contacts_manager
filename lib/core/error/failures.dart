/// Everything that can go wrong, in terms the UI can act on.
///
/// The data layer translates dio and drift exceptions into these and throws
/// them, so no other layer depends on those packages. Sealed, so a `switch`
/// that forgets a case does not compile.
sealed class Failure implements Exception {
  const Failure();
}

/// No connection, or it dropped mid-request.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

/// The server answered with an error status other than 404.
final class ServerFailure extends Failure {
  const ServerFailure(this.statusCode);

  final int statusCode;
}

/// Separate from [ServerFailure] because sync treats it differently: a 404
/// can be expected, as dummyjson never stores the contacts we create.
final class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// The local database could not be read or written.
final class CacheFailure extends Failure {
  const CacheFailure([this.cause]);

  final Object? cause;
}

final class UnknownFailure extends Failure {
  const UnknownFailure([this.cause]);

  final Object? cause;
}
