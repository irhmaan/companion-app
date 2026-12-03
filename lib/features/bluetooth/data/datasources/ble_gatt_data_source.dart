import 'package:blue_connect/features/bluetooth/data/models/gatt_service_model.dart';

abstract interface class BleGattDataSource {
  Future<List<GattServiceModel>> discoverServices(String deviceId);
}
