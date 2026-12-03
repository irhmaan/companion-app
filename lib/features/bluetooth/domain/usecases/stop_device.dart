import 'package:blue_connect/features/bluetooth/domain/repo/ble_repo.dart';

class DisconnectDevice {
  final BleRepository repository;

  const DisconnectDevice(this.repository);

  Future<void> call(String deviceId) {
    return repository.disconnect(deviceId);
  }
}
