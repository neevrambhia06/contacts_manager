import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tells whether the device has a network interface up.
///
/// This is only a hint. Being on Wi-Fi does not mean the internet is
/// reachable, so use it to decide when to try. Only a request succeeding or
/// failing tells whether we are really online.
class ConnectivityService {
  ConnectivityService(this._connectivity);

  final Connectivity _connectivity;

  /// Emits only when the value changes, so switching from Wi-Fi to mobile
  /// data does not look like coming back online.
  Stream<bool> get onStatusChange =>
      _connectivity.onConnectivityChanged.map(_hasNetwork).distinct();

  Future<bool> get isOnline async =>
      _hasNetwork(await _connectivity.checkConnectivity());

  bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(Connectivity()),
);

/// The status now, and every change after that.
final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final service = ref.watch(connectivityServiceProvider);
  yield await service.isOnline;
  yield* service.onStatusChange;
});
