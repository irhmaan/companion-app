import 'package:flutter_blue_plus/flutter_blue_plus.dart';

abstract class BleBondDataSource {
  Stream<BluetoothBondState> bondState(String deviceId);

  Future<void> createBond(String deviceId);
}
