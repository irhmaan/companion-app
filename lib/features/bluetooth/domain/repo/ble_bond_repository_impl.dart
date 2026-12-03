import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../entities/ble_bond.dart';
import 'ble_bond_repository.dart';
import '../../data/datasources/ble_bond_data_source.dart';

class BleBondRepositoryImpl implements BleBondRepository {
  final BleBondDataSource dataSource;

  BleBondRepositoryImpl(this.dataSource);

  @override
  Stream<BleBondStatus> bondState(String deviceId) {
    return dataSource.bondState(deviceId).map(_mapBondState);
  }

  @override
  Future<void> createBond(String deviceId) {
    return dataSource.createBond(deviceId);
  }

  BleBondStatus _mapBondState(BluetoothBondState state) {
    switch (state) {
      case BluetoothBondState.none:
        return BleBondStatus.notBonded;

      case BluetoothBondState.bonding:
        return BleBondStatus.bonding;

      case BluetoothBondState.bonded:
        return BleBondStatus.bonded;
    }
  }
}
