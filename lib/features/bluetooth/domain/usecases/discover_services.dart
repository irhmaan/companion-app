import 'package:blue_connect/features/bluetooth/domain/repo/ble_repo.dart';
import '../entities/ble_service.dart';

class DiscoverServices {
  final BleRepository repository;

  const DiscoverServices(this.repository);

  Future<List<BleService>> call(String deviceId) {
    return repository.discoverServices(deviceId);
  }
}
