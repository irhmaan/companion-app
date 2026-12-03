package com.example.blue_connect

import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.os.Build
import android.Manifest
import android.content.pm.PackageManager
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val channel: String = "com.blue_connect/ble_system"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channel
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "getConnectedGattDeviceIds" -> {
                    try {
                        if (
                            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                            ContextCompat.checkSelfPermission(
                                this,
                                Manifest.permission.BLUETOOTH_CONNECT
                            ) != PackageManager.PERMISSION_GRANTED
                        ) {
                            result.error(
                                "PERMISSION_DENIED",
                                "Bluetooth connect permission is required.",
                                null
                            )
                            return@setMethodCallHandler
                        }

                        val bluetoothManager =
                            getSystemService(BLUETOOTH_SERVICE)
                                    as BluetoothManager

                        val connectedDevices =
                            bluetoothManager.getConnectedDevices(
                                BluetoothProfile.GATT
                            )

                        val deviceIds = connectedDevices.map {
                            it.address
                        }

                        result.success(deviceIds)

                    } catch (e: SecurityException) {
                        result.error(
                            "BLUETOOTH_PERMISSION_ERROR",
                            e.message,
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
