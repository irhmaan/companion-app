import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../domain/entities/ble_bond.dart';
import 'ble_providers.dart';

class BleBondState {
  final BleBondStatus status;
  final bool isRequesting;
  final String? errorMessage;

  const BleBondState({
    this.status = BleBondStatus.unknown,
    this.isRequesting = false,
    this.errorMessage,
  });

  BleBondState copyWith({
    BleBondStatus? status,
    bool? isRequesting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BleBondState(
      status: status ?? this.status,
      isRequesting: isRequesting ?? this.isRequesting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class BleBondController extends StateNotifier<BleBondState> {
  final Ref ref;
  final String deviceId;

  StreamSubscription<BleBondStatus>? _bondSubscription;

  BleBondController({required this.ref, required this.deviceId})
    : super(const BleBondState()) {
    _observeBondState();
  }

  void _observeBondState() {
    final repository = ref.read(bleBondRepositoryProvider);

    _bondSubscription = repository
        .bondState(deviceId)
        .listen(
          (bondStatus) {
            state = state.copyWith(status: bondStatus, clearError: true);
          },
          onError: (Object error) {
            state = state.copyWith(errorMessage: error.toString());
          },
        );
  }

  Future<void> createBond() async {
    if (state.status == BleBondStatus.bonded ||
        state.status == BleBondStatus.bonding ||
        state.isRequesting) {
      return;
    }

    final repository = ref.read(bleBondRepositoryProvider);

    state = state.copyWith(isRequesting: true, clearError: true);

    try {
      await repository.createBond(deviceId);

      if (!mounted) return;

      if (state.status != BleBondStatus.bonded) {
        state = state.copyWith(status: BleBondStatus.bonding);
      }
    } catch (error) {
      if (!mounted) return;

      state = state.copyWith(errorMessage: error.toString());
    } finally {
      if (mounted) {
        state = state.copyWith(isRequesting: false);
      }
    }
  }

  @override
  void dispose() {
    _bondSubscription?.cancel();
    super.dispose();
  }
}

final bleBondProvider = StateNotifierProvider.autoDispose
    .family<BleBondController, BleBondState, String>((ref, deviceId) {
      return BleBondController(ref: ref, deviceId: deviceId);
    });
