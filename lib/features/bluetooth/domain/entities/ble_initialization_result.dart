class BleInitializationResult {
  final String? connectedBondedDeviceId;

  const BleInitializationResult({this.connectedBondedDeviceId});

  bool get hasConnectedBondedDevice => connectedBondedDeviceId != null;
}
