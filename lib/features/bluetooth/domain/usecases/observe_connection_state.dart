import 'package:blue_connect/features/bluetooth/domain/entities/ble_connection.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_connection_repository.dart';

class ObserveConnectionState {
  final BleConnectionRepository repository;

  const ObserveConnectionState(this.repository);

  Stream<BleConnectionState> call(String deviceId) {
    return repository.connectionState(deviceId);
  }
}
