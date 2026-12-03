import '../entities/ble_device.dart';
import '../entities/ble_connection.dart';
import '../entities/ble_service.dart';
import '../entities/ble_enums.dart';

abstract interface class BleRepository {
  // Adapter
  Stream<BleAdapterState> get adapterState;

  // Scanning
  Stream<List<BleDevice>> get scanResults;

  Future<void> startScan({Duration timeout, List<String> withServices});

  Future<void> stopScan();

  // Connection
  Stream<BleConnection> get connectionState;

  Future<void> connect(String deviceId);

  Future<void> disconnect(String deviceId);

  // GATT
  Future<List<BleService>> discoverServices(String deviceId);

  Future<List<int>> readCharacteristic({
    required String deviceId,
    required String serviceUuid,
    required String characteristicUuid,
  });

  Future<void> writeCharacteristic({
    required String deviceId,
    required String serviceUuid,
    required String characteristicUuid,
    required List<int> value,
    required BleWriteMode mode,
  });

  Stream<List<int>> subscribeToCharacteristic({
    required String deviceId,
    required String serviceUuid,
    required String characteristicUuid,
  });
}
