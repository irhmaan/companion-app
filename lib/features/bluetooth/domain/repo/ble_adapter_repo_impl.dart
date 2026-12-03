import 'package:blue_connect/core/errors/app_exceptions.dart';
import 'package:blue_connect/features/bluetooth/data/datasources/ble_datasource.dart';
import 'package:blue_connect/features/bluetooth/domain/entities/ble_enums.dart';
import 'package:blue_connect/features/bluetooth/domain/repo/ble_adapter_repo.dart';

class BleAdapterRepositoryImpl implements BleAdapterRepository {
  final BleDataSource dataSource;

  const BleAdapterRepositoryImpl(this.dataSource);

  @override
  Future<bool> isSupported() async {
    try {
      return await dataSource.isSupported();
    } on AppException {
      rethrow;
    } catch (e) {
      throw BleException('Failed to initialize Bluetooth', cause: e);
    }
  }

  @override
  Stream<BleAdapterState> get adapterState {
    return dataSource.adapterState;
  }
}
