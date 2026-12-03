import 'package:blue_connect/features/bluetooth/domain/entities/ble_device.dart';

class BleScannerState {
  final List<BleDevice> devices;
  final bool isScanning;
  final String nameFilter;
  final String? errorMessage;

  const BleScannerState({
    this.devices = const [],
    this.isScanning = false,
    this.nameFilter = '',
    this.errorMessage,
  });

  List<BleDevice> get filteredDevices {
    if (nameFilter.trim().isEmpty) {
      return devices;
    }

    final query = nameFilter.trim().toLowerCase();

    return devices.where((device) {
      return device.name.toLowerCase().contains(query) ||
          device.id.toLowerCase().contains(query);
    }).toList();
  }

  BleScannerState copyWith({
    List<BleDevice>? devices,
    bool? isScanning,
    String? nameFilter,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BleScannerState(
      devices: devices ?? this.devices,
      isScanning: isScanning ?? this.isScanning,
      nameFilter: nameFilter ?? this.nameFilter,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
