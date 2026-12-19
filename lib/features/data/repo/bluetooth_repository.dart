import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../storage/device_storage.dart';
import '../models/hid_device.dart';
import '../services/bluetooth_platform.dart';

class BluetoothRepository {
  final BluetoothPlatform _platform;
  final DeviceStorage _storage;

  BluetoothRepository(this._platform, this._storage);

  Stream<BondEvent> get bondEvents => _platform.bondEvents;

  Future<bool> requestPermissions() async {
    final sdk = await _platform.getSdkInt();
    if (sdk >= 31) {
      final statuses = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
      ].request();
      return statuses.values.every((s) => s.isGranted);
    } else {
      final status = await Permission.locationWhenInUse.request();
      return status.isGranted;
    }
  }

  Future<bool> isBluetoothEnabled() => _platform.isBluetoothEnabled();

  Future<HidDevice?> restoreSavedDevice() async {
    final saved = await _storage.loadSavedDevice();
    final bondedList = await _platform.getBondedDevices();
    final connectedIds = await _platform.getConnectedGattDeviceIds();
    final connectedUpper = connectedIds.map((e) => e.toUpperCase()).toSet();

    // Case 1: We have a previously saved device in SharedPreferences
    if (saved != null) {
      final isStillBonded = bondedList.any(
        (d) => d.address.toUpperCase() == saved.address.toUpperCase(),
      );
      if (!isStillBonded) {
        return saved.copyWith(bondState: BondState.none, isConnected: false);
      }
      final connected =
          connectedUpper.contains(saved.address.toUpperCase()) ||
          await isDeviceConnected(saved.address);
      return saved.copyWith(
        bondState: BondState.bonded,
        isConnected: connected,
      );
    }

    // Case 2: Nothing saved in app storage yet, but user paired/connected via Android Settings
    for (final bonded in bondedList) {
      final isConnected = connectedUpper.contains(bonded.address.toUpperCase());
      final isEsp32 =
          bonded.name.toLowerCase().contains('esp32') ||
          bonded.name.toLowerCase().contains('remote');

      if (isConnected || isEsp32) {
        final adopted = bonded.copyWith(
          bondState: BondState.bonded,
          isConnected: isConnected,
        );
        await _storage.saveDevice(adopted);
        return adopted;
      }
    }

    return null;
  }

  Future<List<HidDevice>> getBondedDevices() => _platform.getBondedDevices();

  Future<bool> isDeviceConnected(String address) async {
    final systemConnected = await _platform.getConnectedGattDeviceIds();
    if (systemConnected.any(
      (id) => id.toUpperCase() == address.toUpperCase(),
    )) {
      return true;
    }
    final fbpConnected = FlutterBluePlus.connectedDevices;
    return fbpConnected.any(
      (d) => d.remoteId.str.toUpperCase() == address.toUpperCase(),
    );
  }

  Future<void> saveDevice(HidDevice device) => _storage.saveDevice(device);

  Future<void> clearSavedDevice() => _storage.clearSavedDevice();

  Future<bool> removeBond(String address) => _platform.removeBond(address);

  /// Connects GATT first so Android has an active BLE link, then initiates
  /// bonding (or lets the encrypted HID characteristic trigger the passkey prompt).
  Future<void> connectAndBond(String address) async {
    final started = await _platform.createBond(address);
    if (!started) {
      throw Exception('Android Bluetooth stack rejected createBond()');
    }
  }

  Future<bool> connectHid(String address) => _platform.connectHid(address);

  Future<void> disconnectGatt(String address) async {
    final device = BluetoothDevice.fromId(address);
    await device.disconnect();
  }

  Stream<List<HidDevice>> scanForDevices() {
    FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 12),
      androidUsesFineLocation: false,
    );

    return FlutterBluePlus.scanResults.map((results) {
      final seen = <String>{};
      final devices = <HidDevice>[];
      for (final r in results) {
        final addr = r.device.remoteId.str;
        if (seen.add(addr)) {
          final name = r.advertisementData.advName.isNotEmpty
              ? r.advertisementData.advName
              : (r.device.platformName.isNotEmpty
                    ? r.device.platformName
                    : 'Unknown Device');
          devices.add(HidDevice(name: name, address: addr, rssi: r.rssi));
        }
      }
      return devices;
    });
  }

  Future<void> stopScan() => FlutterBluePlus.stopScan();

  Future<BondState> getBondState(String address) =>
      _platform.getBondState(address);
}
