import 'package:blue_connect/core/errors/app_exceptions.dart';
import 'package:blue_connect/features/bluetooth/data/models/ble_device_model.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../domain/entities/ble_enums.dart';
import 'ble_datasource.dart';

class FlutterBlueDataSource implements BleDataSource {
  @override
  Future<bool> isSupported() async {
    try {
      return await FlutterBluePlus.isSupported;
    } catch (e) {
      throw BleException('Unable to check Bluetooth support', cause: e);
    }
  }

  @override
  Stream<BleAdapterState> get adapterState {
    return FlutterBluePlus.adapterState.map(_mapAdapterState);
  }

  BleAdapterState _mapAdapterState(BluetoothAdapterState state) {
    return switch (state.name) {
      'on' => BleAdapterState.poweredOn,
      'off' => BleAdapterState.poweredOff,
      'turningOn' => BleAdapterState.turningOn,
      'turningOff' => BleAdapterState.turningOff,
      'unauthorized' => BleAdapterState.unauthorized,
      'unavailable' => BleAdapterState.unavailable,
      _ => BleAdapterState.unknown,
    };
  }
  // ------------------------------------------
  // Scanning
  // ------------------------------------------

  @override
  Stream<List<BleDeviceModel>> get scanResults {
    return FlutterBluePlus.onScanResults.map((results) {
      return results.map(BleDeviceModel.fromScanResult).toList();
    });
  }

  @override
  Stream<bool> get isScanning {
    return FlutterBluePlus.isScanning;
  }

  @override
  Future<void> startScan({
    required Duration timeout,
    List<String> withServices = const [],
  }) async {
    try {
      if (FlutterBluePlus.isScanningNow) {
        return;
      }

      final serviceFilters = withServices.map((uuid) => Guid(uuid)).toList();

      await FlutterBluePlus.startScan(
        timeout: timeout,
        withServices: serviceFilters,
        continuousUpdates: true,
      );
    } catch (e) {
      throw BleException('Failed to start BLE scanning', cause: e);
    }
  }

  @override
  Future<void> stopScan() async {
    try {
      if (!FlutterBluePlus.isScanningNow) {
        return;
      }

      await FlutterBluePlus.stopScan();
    } catch (e) {
      throw BleException('Failed to stop BLE scanning', cause: e);
    }
  }

  @override
  Future<List<BluetoothDevice>> getBondedDevices() {
    return FlutterBluePlus.bondedDevices;
  }

  @override
  List<BluetoothDevice> getConnectedDevices() {
    return FlutterBluePlus.connectedDevices;
  }
}
