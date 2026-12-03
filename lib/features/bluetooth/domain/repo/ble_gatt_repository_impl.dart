import 'package:blue_connect/features/bluetooth/data/datasources/ble_gatt_data_source.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_gatt_repository.dart';

import '../../domain/entities/gatt_service.dart';

class BleGattRepositoryImpl implements BleGattRepository {
  final BleGattDataSource dataSource;

  const BleGattRepositoryImpl(this.dataSource);

  @override
  Future<List<GattService>> discoverServices(String deviceId) async {
    final models = await dataSource.discoverServices(deviceId);

    return models.map((model) => model.toEntity()).toList();
  }
}
