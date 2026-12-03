import 'dart:async';

import 'package:blue_connect/features/bluetooth/domain/repo/ble_scanner_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/ble_constants.dart';
import '../../../../core/utils/logger.dart';

import '../../domain/entities/ble_device.dart';
import '../../domain/entities/ble_enums.dart';

import 'ble_providers.dart';
import 'ble_scanner_state.dart';

class BleScannerController extends Notifier<BleScannerState> {
  late BleScannerRepository _repository;

  StreamSubscription<List<BleDevice>>? _resultsSubscription;
  StreamSubscription<bool>? _scanningSubscription;

  @override
  BleScannerState build() {
    _repository = ref.watch(bleScannerRepositoryProvider);

    _listenToScanResults();
    _listenToScanningState();

    // Stop scanning when this controller is disposed.
    ref.onDispose(() {
      _resultsSubscription?.cancel();
      _scanningSubscription?.cancel();

      unawaited(_repository.stopScan());
    });

    // Stop an active scan if Bluetooth becomes unavailable.
    ref.listen(bleAdapterStateProvider, (previous, next) {
      final adapterState = next.asData?.value;

      if (adapterState != BleAdapterState.poweredOn && state.isScanning) {
        unawaited(stopScan());
      }
    });

    return const BleScannerState();
  }

  void _listenToScanResults() {
    _resultsSubscription = _repository.scanResults.listen(
      _updateDevices,
      onError: (Object error, StackTrace stackTrace) {
        AppLogger.error(
          'BLE scan results error',
          error: error,
          stackTrace: stackTrace,
        );

        state = state.copyWith(errorMessage: error.toString());
      },
    );
  }

  void _listenToScanningState() {
    _scanningSubscription = _repository.isScanning.listen(
      (scanning) {
        state = state.copyWith(isScanning: scanning);

        if (!scanning) {
          AppLogger.info('BLE scanning stopped');
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        state = state.copyWith(errorMessage: error.toString());
      },
    );
  }

  void _updateDevices(List<BleDevice> incomingDevices) {
    final devices = {for (final device in state.devices) device.id: device};

    for (final device in incomingDevices) {
      devices[device.id] = device;
    }

    final updatedDevices = devices.values.toList()
      ..sort((a, b) {
        return (b.rssi ?? -100).compareTo(a.rssi ?? -100);
      });

    state = state.copyWith(devices: updatedDevices, clearError: true);
  }

  Future<void> startScan({
    Duration timeout = BleConstants.scanTimeout,
    List<String> withServices = const [],
  }) async {
    if (state.isScanning) return;

    final adapterState = ref.read(bleAdapterStateProvider).asData?.value;

    if (adapterState != BleAdapterState.poweredOn) {
      state = state.copyWith(
        errorMessage: 'Please enable Bluetooth before scanning.',
      );
      return;
    }

    try {
      state = state.copyWith(devices: [], errorMessage: null);

      AppLogger.info('Starting BLE scan');

      await _repository.startScan(timeout: timeout, withServices: withServices);
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to start BLE scan',
        error: e,
        stackTrace: stackTrace,
      );

      state = state.copyWith(errorMessage: e.toString(), isScanning: false);
    }
  }

  Future<void> stopScan() async {
    try {
      await _repository.stopScan();
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to stop BLE scan',
        error: e,
        stackTrace: stackTrace,
      );

      state = state.copyWith(errorMessage: e.toString());
    }
  }

  void updateNameFilter(String value) {
    state = state.copyWith(nameFilter: value);
  }

  void clearDevices() {
    state = state.copyWith(devices: []);
  }
}

final bleScannerProvider =
    NotifierProvider.autoDispose<BleScannerController, BleScannerState>(
      BleScannerController.new,
    );
