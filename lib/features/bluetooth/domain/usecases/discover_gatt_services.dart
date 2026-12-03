import 'package:blue_connect/features/bluetooth/domain/repo/ble_gatt_repository.dart';

import '../entities/gatt_service.dart';

class DiscoverGattServices {
  final BleGattRepository repository;

  const DiscoverGattServices(this.repository);

  Future<List<GattService>> call(String deviceId) {
    return repository.discoverServices(deviceId);
  }
}
