import '../entities/ble_enums.dart';

abstract interface class BleAdapterRepository {
  Future<bool> isSupported();

  Stream<BleAdapterState> get adapterState;
}
