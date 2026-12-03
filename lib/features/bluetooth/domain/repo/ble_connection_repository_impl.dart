import 'package:blue_connect/features/bluetooth/data/datasources/ble_connection_data_source.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_connection_repository.dart';

import '../../domain/entities/ble_connection.dart';

class BleConnectionRepositoryImpl implements BleConnectionRepository {
  final BleConnectionDataSource dataSource;

  const BleConnectionRepositoryImpl(this.dataSource);

  @override
  Stream<BleConnectionState> connectionState(String deviceId) {
    return dataSource.connectionState(deviceId);
  }

  @override
  Future<void> connect({required String deviceId, required Duration timeout}) {
    return dataSource.connect(deviceId: deviceId, timeout: timeout);
  }

  @override
  Future<void> disconnect(String deviceId) {
    return dataSource.disconnect(deviceId);
  }
}
