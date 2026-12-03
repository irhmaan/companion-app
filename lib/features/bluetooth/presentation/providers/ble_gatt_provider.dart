import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/gatt_service.dart';
import '../../domain/usecases/discover_gatt_services.dart';
import 'ble_providers.dart';
import 'ble_connection_provider.dart';
import '../../domain/entities/ble_connection.dart';

class BleGattState {
  final String? deviceId;
  final List<GattService> services;
  final bool isDiscovering;
  final String? errorMessage;

  const BleGattState({
    this.deviceId,
    this.services = const [],
    this.isDiscovering = false,
    this.errorMessage,
  });

  BleGattState copyWith({
    String? deviceId,
    List<GattService>? services,
    bool? isDiscovering,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BleGattState(
      deviceId: deviceId ?? this.deviceId,
      services: services ?? this.services,
      isDiscovering: isDiscovering ?? this.isDiscovering,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class BleGattController extends Notifier<BleGattState> {
  late DiscoverGattServices _discoverGattServices;

  int _operationId = 0;

  @override
  BleGattState build() {
    _discoverGattServices = DiscoverGattServices(
      ref.watch(bleGattRepositoryProvider),
    );

    return const BleGattState();
  }

  Future<void> discover(String deviceId) async {
    final connection = ref.read(bleConnectionProvider);

    if (connection.deviceId != deviceId ||
        connection.state != BleConnectionState.connected) {
      state = state.copyWith(
        errorMessage: 'Connect to the device before discovering services.',
      );
      return;
    }

    if (state.isDiscovering) return;

    final operation = ++_operationId;

    state = BleGattState(
      deviceId: deviceId,
      services: state.deviceId == deviceId ? state.services : const [],
      isDiscovering: true,
    );

    try {
      final services = await _discoverGattServices(deviceId);

      if (operation != _operationId) return;

      state = BleGattState(deviceId: deviceId, services: services);
    } catch (error) {
      if (operation != _operationId) return;

      state = BleGattState(deviceId: deviceId, errorMessage: error.toString());
    }
  }

  void clear() {
    ++_operationId;
    state = const BleGattState();
  }
}

final bleGattProvider = NotifierProvider<BleGattController, BleGattState>(
  BleGattController.new,
);
