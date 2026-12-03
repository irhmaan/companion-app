import 'package:blue_connect/features/bluetooth/domain/repo/ble_connection_repository.dart';

class DisconnectDevice {
  final BleConnectionRepository repository;

  const DisconnectDevice(this.repository);

  Future<void> call(String deviceId) {
    return repository.disconnect(deviceId);
  }
}
