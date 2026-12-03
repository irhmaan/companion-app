import 'dart:async';

import 'package:blue_connect/features/bluetooth/domain/repo/ble_connection_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/ble_connection.dart';
import 'ble_providers.dart';

class BleConnectionController extends Notifier<BleConnection> {
  late BleConnectionRepository _repository;

  StreamSubscription<BleConnectionState>? _subscription;

  int _operationId = 0;

  @override
  BleConnection build() {
    _repository = ref.watch(bleConnectionRepositoryProvider);

    ref.onDispose(() {
      _subscription?.cancel();
    });

    return const BleConnection();
  }

  Future<void> connect(String deviceId) async {
    if (state.deviceId == deviceId &&
        state.state == BleConnectionState.connected) {
      return;
    }

    if (state.state == BleConnectionState.connecting) {
      return;
    }

    // Disconnect the previous device before connecting to another.
    if (state.deviceId != null && state.deviceId != deviceId) {
      await disconnect();
    }

    final operation = ++_operationId;

    await _subscription?.cancel();

    state = BleConnection(
      deviceId: deviceId,
      state: BleConnectionState.connecting,
    );

    // Subscribe before connecting so we don't miss state changes.
    _subscription = _repository
        .connectionState(deviceId)
        .listen(
          (connectionstate) {
            if (operation != _operationId) return;

            // Ignore an initial disconnected event while connecting.
            if (connectionstate == BleConnectionState.disconnected &&
                state.state == BleConnectionState.connecting) {
              return;
            }

            if (connectionstate == BleConnectionState.disconnected) {
              state = const BleConnection();
              return;
            }

            state = state.copyWith(status: connectionstate, clearError: true);
          },
          onError: (Object error, StackTrace stackTrace) {
            if (operation != _operationId) return;

            state = state.copyWith(
              status: BleConnectionState.disconnected,
              errorMessage: error.toString(),
            );
          },
        );

    try {
      await _repository.connect(
        deviceId: deviceId,
        timeout: const Duration(seconds: 20),
      );

      if (operation != _operationId) return;

      // The connect Future completed successfully.
      if (state.state == BleConnectionState.connecting) {
        state = state.copyWith(
          status: BleConnectionState.connected,
          clearError: true,
        );
      }
    } catch (error) {
      if (operation != _operationId) return;

      state = BleConnection(
        deviceId: deviceId,
        state: BleConnectionState.disconnected,
        errorMessage: error.toString(),
      );

      // Replace with your project's logger if desired.
    }
  }

  Future<void> disconnect() async {
    final deviceId = state.deviceId;

    if (deviceId == null) return;

    ++_operationId;

    state = state.copyWith(
      status: BleConnectionState.disconnecting,
      clearError: true,
    );

    try {
      await _repository.disconnect(deviceId);

      await _subscription?.cancel();
      _subscription = null;

      state = const BleConnection();
    } catch (error) {
      state = BleConnection(
        deviceId: deviceId,
        state: BleConnectionState.disconnected,
        errorMessage: error.toString(),
      );
    }
  }
}

final bleConnectionProvider =
    NotifierProvider<BleConnectionController, BleConnection>(
      BleConnectionController.new,
    );
