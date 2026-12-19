package com.example.blue_connect

import android.bluetooth.BluetoothProfile
import android.Manifest
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Thin bridge to Android's *system* Bluetooth bond and HID_HOST profile.
 *
 * Channels:
 *   MethodChannel "esp32_remote/bonding"        sdkInt, isBluetoothEnabled, getBondState,
 *                                               createBond, connectHid, removeBond, getBondedDevices
 *   EventChannel  "esp32_remote/bonding_events" {address, state, previous, reason}
 */
class BondingPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private lateinit var context: Context
    private lateinit var methods: MethodChannel
    private lateinit var events: EventChannel

    private var sink: EventChannel.EventSink? = null
    private var receiver: BroadcastReceiver? = null

    

    // ---- FlutterPlugin ---------------------------------------------------------------

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        methods = MethodChannel(binding.binaryMessenger, METHOD_CHANNEL)
        methods.setMethodCallHandler(this)
        events = EventChannel(binding.binaryMessenger, EVENT_CHANNEL)
        events.setStreamHandler(this)
    
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methods.setMethodCallHandler(null)
        events.setStreamHandler(null)
        unregisterReceiver()
        sink = null
    }

    // ---- MethodChannel ---------------------------------------------------------------

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "sdkInt" -> result.success(Build.VERSION.SDK_INT)
            "isBluetoothEnabled" -> result.success(adapter()?.isEnabled == true)
            "getBondState" -> withDevice(call, result) { device ->
                if (!hasConnectPermission()) {
                    result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
                    return@withDevice
                }
                try {
                    result.success(stateName(device.bondState))
                } catch (e: SecurityException) {
                    result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
                }
            }
            "createBond" -> withDevice(call, result) { device ->
                if (!hasConnectPermission()) {
                    result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
                    return@withDevice
                }
                try {
                    if (device.bondState == BluetoothDevice.BOND_BONDED) {
                        result.success(true)
                        return@withDevice
                    }
                    if (device.bondState == BluetoothDevice.BOND_BONDING) {
                        removeBond(device)
                    }
                    val initiated = device.createBond()
                    result.success(initiated)
                } catch (e: SecurityException) {
                    result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
                }
            }
            "connectHid" -> withDevice(call, result) { device ->
                if (!hasConnectPermission()) {
                    result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
                    return@withDevice
                }
                val adapter = adapter() ?: run {
                    result.error("BLUETOOTH_UNAVAILABLE", "No adapter", null)
                    return@withDevice
                }
                try {
                    // Profile 4 = BluetoothProfile.HID_HOST
                    adapter.getProfileProxy(context, object : BluetoothProfile.ServiceListener {
                        override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
                            try {
                                val connectMethod = proxy.javaClass.getMethod("connect", BluetoothDevice::class.java)
                                val ok = connectMethod.invoke(proxy, device) as? Boolean ?: false
                                result.success(ok)
                            } catch (e: Exception) {
                                result.error("HID_CONNECT_ERROR", e.message, null)
                            } finally {
                                adapter.closeProfileProxy(profile, proxy)
                            }
                        }
                        override fun onServiceDisconnected(profile: Int) {}
                    }, 4)
                } catch (e: SecurityException) {
                    result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
                }
            }
            "removeBond" -> withDevice(call, result) { result.success(removeBond(it)) }
            "getBondedDevices" -> withAdapter(result) { adapter ->
                if (!hasConnectPermission()) {
                    result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
                    return@withAdapter
                }
                try {
                    val list = adapter.bondedDevices.orEmpty().map {
                        mapOf("address" to it.address, "name" to it.name)
                    }
                    result.success(list)
                } catch (e: SecurityException) {
                    result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
                }
            }
            else -> result.notImplemented()
        }
    }

   
    /** Resolves the BluetoothDevice for call["address"], or reports a typed error. */
    private fun withDevice(
        call: MethodCall,
        result: MethodChannel.Result,
        block: (BluetoothDevice) -> Unit,
    ) {
        val address = call.argument<String>("address")
        if (address == null || !BluetoothAdapter.checkBluetoothAddress(address)) {
            result.error("BAD_ADDRESS", "Not a valid Bluetooth address: $address", null)
            return
        }
        withAdapter(result) { adapter ->
            try {
                block(adapter.getRemoteDevice(address))
            } catch (e: SecurityException) {
                result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
            }
        }
    }

    private fun withAdapter(result: MethodChannel.Result, block: (BluetoothAdapter) -> Unit) {
        val adapter = adapter()
        when {
            adapter == null -> result.error("BLUETOOTH_UNAVAILABLE", "No Bluetooth adapter", null)
            !hasConnectPermission() -> result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
            else -> try {
                block(adapter)
            } catch (e: SecurityException) {
                result.error("NO_PERMISSION", "BLUETOOTH_CONNECT was denied", null)
            }
        }
    }

    // ---- EventChannel: bond state changes --------------------------------------------

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        registerReceiver()
    }

    override fun onCancel(arguments: Any?) {
        unregisterReceiver()
        sink = null
    }

    private fun registerReceiver() {
        if (receiver != null) return
        val r = object : BroadcastReceiver() {
            override fun onReceive(ctx: Context, intent: Intent) {
                if (intent.action != BluetoothDevice.ACTION_BOND_STATE_CHANGED) return
                val device = deviceFrom(intent) ?: return
                val payload = mapOf(
                    "address" to device.address,
                    "state" to stateName(intent.getIntExtra(BluetoothDevice.EXTRA_BOND_STATE, BluetoothDevice.ERROR)),
                    "previous" to stateName(intent.getIntExtra(BluetoothDevice.EXTRA_PREVIOUS_BOND_STATE, BluetoothDevice.ERROR)),
                    "reason" to intent.getIntExtra(EXTRA_REASON, -1).takeIf { it >= 0 },
                )
                sink?.success(payload)
            }
        }
        val filter = IntentFilter(BluetoothDevice.ACTION_BOND_STATE_CHANGED)
        if (Build.VERSION.SDK_INT >= 33) {
            context.registerReceiver(r, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            context.registerReceiver(r, filter)
        }
        receiver = r
    }

    private fun unregisterReceiver() {
        receiver?.let {
            try {
                context.unregisterReceiver(it)
            } catch (_: IllegalArgumentException) {
                // already unregistered
            }
        }
        receiver = null
    }

    // ---- helpers ---------------------------------------------------------------------

    private fun adapter(): BluetoothAdapter? =
        (context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter

    private fun hasConnectPermission(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
                context.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED

    @Suppress("DEPRECATION")
    private fun deviceFrom(intent: Intent): BluetoothDevice? =
        if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE, BluetoothDevice::class.java)
        } else {
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
        }

    /** removeBond() is a hidden API; reflection is the long-standing way to call it. */
    private fun removeBond(device: BluetoothDevice): Boolean = try {
        device.javaClass.getMethod("removeBond").invoke(device) as? Boolean ?: false
    } catch (_: Exception) {
        false
    }

    private fun stateName(state: Int): String = when (state) {
        BluetoothDevice.BOND_NONE -> "none"
        BluetoothDevice.BOND_BONDING -> "bonding"
        BluetoothDevice.BOND_BONDED -> "bonded"
        else -> "unknown"
    }

    companion object {
        const val METHOD_CHANNEL = "esp32_remote/bonding"
        const val EVENT_CHANNEL = "esp32_remote/bonding_events"
        private const val EXTRA_REASON = "android.bluetooth.device.extra.REASON"
    
    }
}