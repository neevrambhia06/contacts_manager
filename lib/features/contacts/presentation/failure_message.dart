import 'package:flutter/material.dart';

import '../../../core/error/failures.dart';

String failureMessage(Failure failure) => switch (failure) {
  NetworkFailure() => "You're offline",
  TimeoutFailure() => 'The server took too long to answer',
  ServerFailure(:final statusCode) => 'The server had a problem ($statusCode)',
  NotFoundFailure() => 'This contact no longer exists',
  CacheFailure() => "Couldn't access the contacts on this device",
  UnknownFailure() => 'Something went wrong',
};

void showFailure(BuildContext context, Failure failure) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(failureMessage(failure))));
}
