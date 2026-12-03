import 'package:blue_connect/features/bluetooth/data/models/ble_device_model.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../domain/entities/ble_enums.dart';

abstract interface class BleDataSource {
  // Adapter
  Future<bool> isSupported();

  Stream<BleAdapterState> get adapterState;

  // Scanner
  Stream<List<BleDeviceModel>> get scanResults;

  Stream<bool> get isScanning;

  Future<void> startScan({
    required Duration timeout,
    List<String> withServices = const [],
  });

  Future<void> stopScan();

  Future<List<BluetoothDevice>> getBondedDevices();

  List<BluetoothDevice> getConnectedDevices();
}
