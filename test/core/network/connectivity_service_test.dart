import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:contacts_manager/core/network/connectivity_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockConnectivity extends Mock implements Connectivity {}

void main() {
  late MockConnectivity connectivity;
  late ConnectivityService service;

  setUp(() {
    connectivity = MockConnectivity();
    service = ConnectivityService(connectivity);
  });

  test('onStatusChange ignores changes between two kinds of network', () {
    when(() => connectivity.onConnectivityChanged).thenAnswer(
      (_) => Stream.fromIterable([
        [ConnectivityResult.wifi],
        [ConnectivityResult.mobile],
        [ConnectivityResult.none],
        [ConnectivityResult.wifi, ConnectivityResult.vpn],
      ]),
    );

    expect(
      service.onStatusChange,
      emitsInOrder([true, false, true, emitsDone]),
    );
  });

  test('isOnline is false only when there is no network', () async {
    when(() => connectivity.checkConnectivity())
        .thenAnswer((_) async => [ConnectivityResult.none]);
    expect(await service.isOnline, isFalse);

    when(() => connectivity.checkConnectivity())
        .thenAnswer((_) async => [ConnectivityResult.mobile]);
    expect(await service.isOnline, isTrue);
  });
}
