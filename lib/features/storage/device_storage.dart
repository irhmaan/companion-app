import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/hid_device.dart';

class DeviceStorage {
  static const _savedDeviceKey = 'saved_esp32_device';

  Future<void> saveDevice(HidDevice device) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_savedDeviceKey, jsonEncode(device.toJson()));
  }

  Future<HidDevice?> loadSavedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_savedDeviceKey);
    if (raw == null) return null;
    try {
      return HidDevice.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSavedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_savedDeviceKey);
  }
}
