import 'package:blue_connect/core/errors/app_exceptions.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fbp;

import '../models/gatt_characteristic_model.dart';
import '../models/gatt_service_model.dart';
import 'ble_gatt_data_source.dart';

class FlutterBlueGattDataSource implements BleGattDataSource {
  @override
  Future<List<GattServiceModel>> discoverServices(String deviceId) async {
    try {
      final device = fbp.BluetoothDevice.fromId(deviceId);

      if (!device.isConnected) {
        throw BleException('Device is not connected.');
      }

      final services = await device.discoverServices();

      return services.map((service) {
        final characteristics = service.characteristics.map((characteristic) {
          final properties = characteristic.properties;

          return GattCharacteristicModel(
            uuid: characteristic.uuid.str,
            canRead: properties.read,
            canWrite: properties.write,
            canWriteWithoutResponse: properties.writeWithoutResponse,
            canNotify: properties.notify,
            canIndicate: properties.indicate,
          );
        }).toList();

        return GattServiceModel(
          uuid: service.uuid.str,
          isPrimary: service.isPrimary,
          characteristics: characteristics,
        );
      }).toList();
    } on BleException {
      rethrow;
    } catch (error) {
      throw BleException('Failed to discover GATT services: $error');
    }
  }
}
