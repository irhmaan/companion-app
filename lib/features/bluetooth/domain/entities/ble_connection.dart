enum BleConnectionState {
  disconnected,
  connecting,
  connected,
  ready,
  disconnecting,
  // failed,
}

class BleConnection {
  final String? deviceId;
  final BleConnectionState state;
  final String? errorMessage;

  const BleConnection({
    this.deviceId,
    this.state = BleConnectionState.disconnected,
    this.errorMessage,
  });

  bool get isConnected =>
      state == BleConnectionState.connected ||
      state == BleConnectionState.ready;

  bool get isConnecting => state == BleConnectionState.connecting;

  bool get isReady => state == BleConnectionState.ready;

  BleConnection copyWith({
    String? deviceId,
    BleConnectionState? status,
    String? errorMessage,
    bool clearDeviceId = false,
    bool clearError = false,
  }) {
    return BleConnection(
      deviceId: clearDeviceId ? null : deviceId ?? this.deviceId,
      state: status ?? state,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
