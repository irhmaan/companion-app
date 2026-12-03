abstract final class BleConstants {
  static const scanTimeout = Duration(seconds: 10);

  static const connectionTimeout = Duration(seconds: 15);

  static const reconnectDelay = Duration(seconds: 3);

  static const maxReconnectAttempts = 3;

  static const defaultMtu = 23;
}
