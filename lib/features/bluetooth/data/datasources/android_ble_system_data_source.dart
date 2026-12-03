import 'package:flutter/services.dart';

class AndroidBleSystemDataSource {
  static const MethodChannel _channel =
  MethodChannel('com.blue_connect/ble_system');

  Future<List<String>> getConnectedGattDeviceIds() async {
    final result = await _channel.invokeListMethod<String>(
      'getConnectedGattDeviceIds',
    );

    return result ?? [];
  }
}