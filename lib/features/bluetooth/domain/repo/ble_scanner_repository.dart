import '../entities/ble_device.dart';

abstract interface class BleScannerRepository {
  Stream<List<BleDevice>> get scanResults;

  Stream<bool> get isScanning;

  Future<void> startScan({
    required Duration timeout,
    List<String> withServices,
  });

  Future<void> stopScan();
}
