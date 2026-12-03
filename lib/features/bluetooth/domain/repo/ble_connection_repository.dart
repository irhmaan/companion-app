import '../entities/ble_connection.dart';

abstract interface class BleConnectionRepository {
  Stream<BleConnectionState> connectionState(String deviceId);

  Future<void> connect({required String deviceId, required Duration timeout});

  Future<void> disconnect(String deviceId);
}
