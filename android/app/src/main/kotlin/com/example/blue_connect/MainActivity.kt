package com.example.blue_connect

import android.Manifest
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.content.pm.PackageManager
import android.os.Build

import com.example.blue_connect.BondingPlugin

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(
        flutterEngine: FlutterEngine
    ) {
        super.configureFlutterEngine(flutterEngine)

        // Register bonding plugin.
        flutterEngine.plugins.add(BondingPlugin())

        // Register BLE system channel.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.blue_connect/ble_system"
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "getConnectedGattDeviceIds" -> {

                    if (
                        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                        checkSelfPermission(
                            Manifest.permission.BLUETOOTH_CONNECT
                        ) != PackageManager.PERMISSION_GRANTED
                    ) {
                        result.error(
                            "NO_PERMISSION",
                            "BLUETOOTH_CONNECT permission denied",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    try {
                        val bluetoothManager =
                            getSystemService(BLUETOOTH_SERVICE) as BluetoothManager

                        val gattDevices = bluetoothManager.getConnectedDevices(
                            BluetoothProfile.GATT
                        )

                        val hidDevices = try {
                            bluetoothManager.getConnectedDevices(4) // BluetoothProfile.HID_HOST
                        } catch (_: Exception) {
                            emptyList()
                        }

                        val allAddresses = (gattDevices + hidDevices)
                            .map { it.address }
                            .distinct()

                        result.success(allAddresses)

                    } catch (e: SecurityException) {
                        result.error(
                            "NO_PERMISSION",
                            "Bluetooth permission denied",
                            null
                        )
                    } catch (e: Exception) {
                        result.error(
                            "BLE_SYSTEM_ERROR",
                            e.message,
                            null
                        )
                    }
                }

                else -> result.notImplemented()
            }
        }
    }
}