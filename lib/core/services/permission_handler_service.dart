import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import 'permission_service.dart';

class PermissionHandlerService implements PermissionService {
  final DeviceInfoPlugin _deviceInfo;

  PermissionHandlerService({DeviceInfoPlugin? deviceInfo})
    : _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  ph.Permission _mapPermission(AppPermission permission) {
    return switch (permission) {
      AppPermission.bluetoothScan => ph.Permission.bluetoothScan,
      AppPermission.bluetoothConnect => ph.Permission.bluetoothConnect,
      AppPermission.location => ph.Permission.locationWhenInUse,
    };
  }

  @override
  Future<bool> isGranted(AppPermission permission) async {
    final status = await _mapPermission(permission).status;

    return status.isGranted;
  }

  @override
  Future<bool> request(AppPermission permission) async {
    final status = await _mapPermission(permission).request();

    return status.isGranted;
  }

  @override
  Future<bool> requestBlePermissions() async {
    if (Platform.isAndroid) {
      final android = await _deviceInfo.androidInfo;

      // Android 12+
      if (android.version.sdkInt >= 31) {
        final statuses = await [
          ph.Permission.bluetoothScan,
          ph.Permission.bluetoothConnect,
        ].request();

        return statuses.values.every((status) => status.isGranted);
      }

      // Android 6 through Android 11.
      if (android.version.sdkInt >= 23) {
        final status = await ph.Permission.locationWhenInUse.request();

        return status.isGranted;
      }

      // Android versions below 6 do not require runtime permissions.
      return true;
    }

    // On iOS, FlutterBluePlus handles Bluetooth authorization.
    return true;
  }

  @override
  Future<bool> openSettings() {
    return ph.openAppSettings();
  }
}
