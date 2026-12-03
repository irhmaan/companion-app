import 'package:blue_connect/features/bluetooth/domain/repo/ble_connection_repository.dart';

class ConnectDevice {
  final BleConnectionRepository repository;

  const ConnectDevice(this.repository);

  Future<void> call({
    required String deviceId,
    Duration timeout = const Duration(seconds: 20),
  }) {
    return repository.connect(deviceId: deviceId, timeout: timeout);
  }
}
