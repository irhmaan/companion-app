enum AppPermission { bluetoothScan, bluetoothConnect, location }

abstract interface class PermissionService {
  Future<bool> isGranted(AppPermission permission);

  Future<bool> request(AppPermission permission);

  Future<bool> requestBlePermissions();

  Future<bool> openSettings();
}
