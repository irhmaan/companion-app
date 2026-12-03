import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fbp;

import '../../domain/entities/ble_connection.dart';
import 'ble_connection_data_source.dart';

class FlutterBlueConnectionDataSource implements BleConnectionDataSource {
  final Map<String, fbp.BluetoothDevice> _devices = {};

  // Use License.commercial instead if your app requires commercial licensing.
  static const fbp.License _license = fbp.License.nonprofit;

  fbp.BluetoothDevice _deviceFor(String deviceId) {
    return _devices.putIfAbsent(
      deviceId,
      () => fbp.BluetoothDevice.fromId(deviceId),
    );
  }

  BleConnectionState _mapState(fbp.BluetoothConnectionState state) {
    switch (state) {
      // case fbp.BluetoothConnectionState.connecting:
      // return BleConnectionState.connecting;
      case fbp.BluetoothConnectionState.connected:
        return BleConnectionState.connected;
      // case fbp.BluetoothConnectionState.disconnecting:
      //   return BleConnectionState.disconnecting;
      case fbp.BluetoothConnectionState.disconnected:
        return BleConnectionState.disconnected;
    }
  }

  @override
  Stream<BleConnectionState> connectionState(String deviceId) {
    return _deviceFor(deviceId).connectionState.map(_mapState);
  }

  @override
  Future<void> connect({
    required String deviceId,
    required Duration timeout,
  }) async {
    final device = _deviceFor(deviceId);

    await device.connect(
      license: _license,
      timeout: timeout,
      autoConnect: false,
    );
  }

  @override
  Future<void> disconnect(String deviceId) async {
    final device = _deviceFor(deviceId);
    await device.disconnect();
  }
}
