import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../domain/entities/ble_device.dart';

class BleDeviceModel {
  final String id;
  final String name;
  final int rssi;

  final List<String> serviceUuids;
  final bool isConnectable;
  final List<int> manufacturerData;

  const BleDeviceModel({
    required this.id,
    required this.name,
    required this.rssi,
    required this.serviceUuids,
    required this.isConnectable,
    required this.manufacturerData,
  });

  factory BleDeviceModel.fromScanResult(ScanResult result) {
    final device = result.device;
    final advertisement = result.advertisementData;

    final name = advertisement.advName.isNotEmpty
        ? advertisement.advName
        : device.platformName;

    return BleDeviceModel(
      id: device.remoteId.str,
      name: name.isNotEmpty ? name : 'Unknown Device',
      rssi: result.rssi,
      serviceUuids: advertisement.serviceUuids.map((uuid) => uuid.str).toList(),
      isConnectable: advertisement.connectable,
      manufacturerData: advertisement.manufacturerData.values
          .expand((data) => data)
          .toList(),
    );
  }

  BleDevice toEntity() {
    return BleDevice(
      id: id,
      name: name,
      rssi: rssi,
      advertisedServiceUuids: serviceUuids,
      isConnectable: isConnectable,
      manufacturerData: manufacturerData,
      lastSeen: DateTime.now(),
    );
  }
}
