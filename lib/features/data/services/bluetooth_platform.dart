import 'package:flutter/services.dart';
import '../../../core/constants/bluetooth_channels.dart';
import '../models/hid_device.dart';

class BluetoothPlatform {
  final MethodChannel _bondingChannel = const MethodChannel(
    BluetoothChannels.bondingMethod,
  );
  final EventChannel _bondingEventChannel = const EventChannel(
    BluetoothChannels.bondingEvents,
  );

  final MethodChannel _bleSystemChannel = const MethodChannel(
    BluetoothChannels.bleSystemMethod,
  );

  Future<int> getSdkInt() async {
    return await _bondingChannel.invokeMethod<int>('sdkInt') ?? 0;
  }

  Future<bool> isBluetoothEnabled() async {
    return await _bondingChannel.invokeMethod<bool>('isBluetoothEnabled') ??
        false;
  }

  Future<BondState> getBondState(String address) async {
    final result = await _bondingChannel.invokeMethod<String>('getBondState', {
      'address': address,
    });
    return BondState.fromNative(result);
  }

  Future<bool> createBond(String address) async {
    final result = await _bondingChannel.invokeMethod<bool>('createBond', {
      'address': address,
    });
    return result ?? false;
  }

  Future<bool> removeBond(String address) async {
    final result = await _bondingChannel.invokeMethod<bool>('removeBond', {
      'address': address,
    });
    return result ?? false;
  }

  Future<List<HidDevice>> getBondedDevices() async {
    final raw = await _bondingChannel.invokeMethod<List<dynamic>>(
      'getBondedDevices',
    );
    if (raw == null) return [];
    return raw.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      return HidDevice(
        name: (map['name'] as String?)?.isNotEmpty == true
            ? map['name'] as String
            : 'ESP32 HID Remote',
        address: map['address'] as String,
        bondState: BondState.bonded,
      );
    }).toList();
  }

  Future<List<String>> getConnectedGattDeviceIds() async {
    final raw = await _bleSystemChannel.invokeMethod<List<dynamic>>(
      'getConnectedGattDeviceIds',
    );
    return raw?.cast<String>() ?? [];
  }

  Stream<BondEvent> get bondEvents {
    return _bondingEventChannel.receiveBroadcastStream().map((event) {
      return BondEvent.fromMap(event as Map<dynamic, dynamic>);
    });
  }

  Future<bool> connectHid(String address) async {
    final result = await _bondingChannel.invokeMethod<bool>('connectHid', {
      'address': address,
    });
    return result ?? false;
  }
}
