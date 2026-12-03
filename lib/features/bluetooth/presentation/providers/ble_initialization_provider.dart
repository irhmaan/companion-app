import 'package:blue_connect/core/errors/app_exceptions.dart';
import 'package:blue_connect/features/bluetooth/domain/entities/ble_initialization_result.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/logger.dart';

import 'ble_providers.dart';

class BleInitializationController
    extends AsyncNotifier<BleInitializationResult> {
  @override
  Future<BleInitializationResult> build() async {
    return const BleInitializationResult();
  }

  Future<void> initialize() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final permissions = ref.read(permissionServiceProvider);

      final permissionGranted = await permissions.requestBlePermissions();

      if (!permissionGranted) {
        throw const PermissionException(
          'Bluetooth permissions were not granted.',
        );
      }

      final repository = ref.read(bleAdapterRepositoryProvider);

      final supported = await repository.isSupported();

      if (!supported) {
        throw const BleException(
          'Bluetooth Low Energy is not supported on this device.',
        );
      }

      // Check connected devices.
      final androidBle = ref.read(androidBleSystemDataSourceProvider);

      final connectedDeviceIds = await androidBle.getConnectedGattDeviceIds();

      final bondedDevices = await FlutterBluePlus.bondedDevices;

      final bondedIds = bondedDevices
          .map((device) => device.remoteId.str.toUpperCase())
          .toSet();

      final connectedBondedDeviceId = connectedDeviceIds
          .where((id) => bondedIds.contains(id.toUpperCase()))
          .firstOrNull;

      AppLogger.info('Android connected GATT devices: $connectedDeviceIds');
      AppLogger.info('Android bonded devices: $bondedIds');

      AppLogger.info(
        'Connected + bonded match: ${connectedBondedDeviceId ?? "NONE"}',
      );

      return BleInitializationResult(
        connectedBondedDeviceId: connectedBondedDeviceId,
      );
    });

    if (state.hasError) {
      AppLogger.error(
        'BLE initialization failed',
        error: state.error,
        stackTrace: state.stackTrace,
      );
    }
  }
}

final bleInitializationProvider =
    AsyncNotifierProvider<BleInitializationController, BleInitializationResult>(
      BleInitializationController.new,
    );
