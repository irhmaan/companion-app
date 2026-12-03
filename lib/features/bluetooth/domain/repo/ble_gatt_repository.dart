import '../entities/gatt_service.dart';

abstract interface class BleGattRepository {
  Future<List<GattService>> discoverServices(String deviceId);
}
