import '../entities/ble_bond.dart';

abstract class BleBondRepository {
  Stream<BleBondStatus> bondState(String deviceId);

  Future<void> createBond(String deviceId);
}
