import 'package:blue_connect/features/bluetooth/domain/repo/ble_scanner_repository.dart';
import '../entities/ble_device.dart';

class ScanDevices {
  final BleScannerRepository repository;

  const ScanDevices(this.repository);

  Stream<List<BleDevice>> get results => repository.scanResults;

  Stream<bool> get isScanning => repository.isScanning;

  Future<void> call({
    Duration timeout = const Duration(seconds: 10),
    List<String> services = const [],
  }) {
    return repository.startScan(timeout: timeout, withServices: services);
  }

  Future<void> stop() {
    return repository.stopScan();
  }
}
