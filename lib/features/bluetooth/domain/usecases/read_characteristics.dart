import 'package:blue_connect/features/bluetooth/domain/repo/ble_repo.dart';

class ReadCharacteristic {
  final BleRepository repository;

  const ReadCharacteristic(this.repository);

  Future<List<int>> call({
    required String deviceId,
    required String serviceUuid,
    required String characteristicUuid,
  }) {
    return repository.readCharacteristic(
      deviceId: deviceId,
      serviceUuid: serviceUuid,
      characteristicUuid: characteristicUuid,
    );
  }
}
