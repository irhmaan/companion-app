import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'ble_bond_data_source.dart';

class FlutterBlueBondDataSource implements BleBondDataSource {
  @override
  Stream<BluetoothBondState> bondState(String deviceId) {
    final device = BluetoothDevice.fromId(deviceId);
    return device.bondState;
  }

  @override
  Future<void> createBond(String deviceId) async {
    final device = BluetoothDevice.fromId(deviceId);

    if (!device.isConnected) {
      throw StateError('Device must be connected before bonding.');
    }

    await device.createBond();
  }
}
