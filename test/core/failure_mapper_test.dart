import 'package:contacts_manager/core/error/exceptions.dart';
import 'package:contacts_manager/core/error/failure_mapper.dart';
import 'package:contacts_manager/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each remote exception becomes the matching failure', () {
    Matcher serverFailure(int status) =>
        isA<ServerFailure>().having((f) => f.statusCode, 'status', status);

    expect(const RequestTimeoutException().toFailure(), isA<TimeoutFailure>());
    expect(const NoConnectionException().toFailure(), isA<NetworkFailure>());
    expect(const NotFoundException().toFailure(), isA<NotFoundFailure>());
    expect(const ClientException(400).toFailure(), serverFailure(400));
    expect(const ServerException(503).toFailure(), serverFailure(503));
    expect(const UnexpectedException('x').toFailure(), isA<UnknownFailure>());
  });
}
