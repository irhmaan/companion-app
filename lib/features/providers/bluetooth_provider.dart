import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/models/hid_device.dart';
import '../data/repo/bluetooth_repository.dart';
import '../data/services/bluetooth_platform.dart';
import '../storage/device_storage.dart';

class BluetoothAppState {
  final bool isBluetoothEnabled;
  final bool isLoading;
  final bool isScanning;
  final bool isConnecting;
  final HidDevice? savedDevice;
  final List<HidDevice> discoveredDevices;
  final String? errorMessage;
  final int? batteryLevel;

  const BluetoothAppState({
    this.isBluetoothEnabled = false,
    this.isLoading = true,
    this.isScanning = false,
    this.isConnecting = false,
    this.savedDevice,
    this.discoveredDevices = const [],
    this.errorMessage,
    this.batteryLevel,
  });

  BluetoothAppState copyWith({
    bool? isBluetoothEnabled,
    bool? isLoading,
    bool? isScanning,
    bool? isConnecting,
    HidDevice? savedDevice,
    bool clearSavedDevice = false,
    List<HidDevice>? discoveredDevices,
    String? errorMessage,
    bool clearError = false,
    int? batteryLevel,
    bool clearBatteryLevel = false,
  }) {
    return BluetoothAppState(
      isBluetoothEnabled: isBluetoothEnabled ?? this.isBluetoothEnabled,
      isLoading: isLoading ?? this.isLoading,
      isScanning: isScanning ?? this.isScanning,
      isConnecting: isConnecting ?? this.isConnecting,
      savedDevice: clearSavedDevice ? null : (savedDevice ?? this.savedDevice),
      discoveredDevices: discoveredDevices ?? this.discoveredDevices,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      batteryLevel: clearBatteryLevel
          ? null
          : batteryLevel ?? this.batteryLevel,
    );
  }
}

final bluetoothPlatformProvider = Provider((ref) => BluetoothPlatform());
final deviceStorageProvider = Provider((ref) => DeviceStorage());
final bluetoothRepositoryProvider = Provider((ref) {
  return BluetoothRepository(
    ref.read(bluetoothPlatformProvider),
    ref.read(deviceStorageProvider),
  );
});

final bluetoothControllerProvider =
    StateNotifierProvider<BluetoothController, BluetoothAppState>((ref) {
      return BluetoothController(ref.read(bluetoothRepositoryProvider));
    });

class BluetoothController extends StateNotifier<BluetoothAppState> {
  final BluetoothRepository _repo;
  StreamSubscription<BondEvent>? _bondSub;
  StreamSubscription<List<HidDevice>>? _scanSub;
  StreamSubscription<BluetoothAdapterState>? _adapterSub;
  Timer? _connectionMonitorTimer;
  HidDevice? _pendingDevice;

  BluetoothController(this._repo) : super(const BluetoothAppState()) {
    _init();
  }

  Future<void> _init() async {
    await _repo.requestPermissions();

    final btEnabled = await _repo.isBluetoothEnabled();
    state = state.copyWith(isBluetoothEnabled: btEnabled);

    // Monitor Bluetooth adapter state
    _adapterSub = FlutterBluePlus.adapterState.listen((adapterState) {
      state = state.copyWith(
        isBluetoothEnabled: adapterState == BluetoothAdapterState.on,
      );
    });

    // Listen to Android system bond state changes
    _bondSub = _repo.bondEvents.listen(_handleBondEvent);

    // Restore saved ESP32 and verify if still bonded
    final restored = await _repo.restoreSavedDevice();
    state = state.copyWith(savedDevice: restored, isLoading: false);

    if (restored != null) {
      _startConnectionMonitor();
      if (!restored.isConnected) {
        // Attempt background reconnection if bonded
        reconnect();
      }
    }
  }

  Future<void> _handleBondEvent(BondEvent event) async {
    final targetAddress = event.address.toUpperCase();
    final currentSaved = state.savedDevice;

    if (event.state == BondState.bonding) {
      if (currentSaved?.address.toUpperCase() == targetAddress) {
        state = state.copyWith(
          savedDevice: currentSaved!.copyWith(bondState: BondState.bonding),
        );
      }
      return;
    }

    if (event.state == BondState.bonded) {
      final deviceToSave =
          (_pendingDevice?.address.toUpperCase() == targetAddress)
          ? _pendingDevice!
          : (currentSaved ??
                HidDevice(name: 'ESP32 HID Remote', address: event.address));

      final bondedDevice = deviceToSave.copyWith(
        bondState: BondState.bonded,
        isConnected: false,
      );

      await _repo.saveDevice(bondedDevice);
      _pendingDevice = null;

      state = state.copyWith(
        savedDevice: bondedDevice,
        isConnecting: true,
        clearError: true,
      );

      // Now that Android holds the bond, connect GATT/HID so HID reports work
      await _connectHid(bondedDevice);
      _startConnectionMonitor();
      return;
    }

    if (event.state == BondState.none) {
      state = state.copyWith(
        isConnecting: false,
        errorMessage: event.reason != null
            ? 'Bonding failed (code ${event.reason}). Check passkey and try again.'
            : 'Device unbonded.',
      );
      if (currentSaved?.address.toUpperCase() == targetAddress) {
        state = state.copyWith(
          savedDevice: currentSaved!.copyWith(
            bondState: BondState.none,
            isConnected: false,
          ),
        );
      }
    }
  }

  Future<void> startScan() async {
    final granted = await _repo.requestPermissions();
    if (!granted) {
      state = state.copyWith(
        errorMessage: 'Bluetooth permissions are required to scan.',
      );
      return;
    }

    await _scanSub?.cancel();

    // Seed with Android's already-bonded devices (since connected BLE devices stop advertising)
    final bonded = await _repo.getBondedDevices();
    final connectedIds = await Future.wait(
      bonded.map((d) => _repo.isDeviceConnected(d.address)),
    );
    final initialDevices = <HidDevice>[
      for (int i = 0; i < bonded.length; i++)
        bonded[i].copyWith(
          bondState: BondState.bonded,
          isConnected: connectedIds[i],
        ),
    ];

    state = state.copyWith(
      isScanning: true,
      discoveredDevices: initialDevices,
      clearError: true,
    );

    _scanSub = _repo.scanForDevices().listen(
      (scannedDevices) {
        final merged = <String, HidDevice>{
          for (final d in initialDevices) d.address.toUpperCase(): d,
        };
        for (final d in scannedDevices) {
          merged.putIfAbsent(d.address.toUpperCase(), () => d);
        }
        state = state.copyWith(discoveredDevices: merged.values.toList());
      },
      onError: (e) {
        state = state.copyWith(
          isScanning: false,
          errorMessage: 'Scan error: $e',
        );
      },
    );

    Future.delayed(const Duration(seconds: 12), () {
      if (mounted && state.isScanning) {
        state = state.copyWith(isScanning: false);
      }
    });
  }

  Future<void> stopScan() async {
    await _repo.stopScan();
    await _scanSub?.cancel();
    state = state.copyWith(isScanning: false);
  }

  Future<void> selectAndBondDevice(HidDevice device) async {
    await stopScan();
    _pendingDevice = device;

    state = state.copyWith(
      savedDevice: device.copyWith(
        bondState: BondState.bonding,
        isConnected: false,
      ),
      isConnecting: true,
      clearError: true,
    );

    try {
      await Future.delayed(const Duration(milliseconds: 250));
      await _repo.connectAndBond(device.address);
    } catch (e) {
      state = state.copyWith(
        isConnecting: false,
        savedDevice: device.copyWith(
          bondState: BondState.none,
          isConnected: false,
        ),
        errorMessage: 'Connection failed: $e',
      );
      return;
    }
    // Start polling OS bond + connection state immediately so even if the
    // system passkey dialog pauses the Activity, we catch BOND_BONDED reliably.
    _startConnectionMonitor();

    // 25s safety check: verify actual OS state before declaring timeout
    Future.delayed(const Duration(seconds: 25), () async {
      if (!mounted) return;
      final actualBond = await _repo.getBondState(device.address);
      if (actualBond == BondState.bonded) {
        final connected = await _repo.isDeviceConnected(device.address);
        final bondedDev = device.copyWith(
          bondState: BondState.bonded,
          isConnected: connected,
        );
        await _repo.saveDevice(bondedDev);
        state = state.copyWith(
          savedDevice: bondedDev,
          isConnecting: false,
          clearError: true,
        );
      } else if (state.isConnecting) {
        state = state.copyWith(
          isConnecting: false,
          savedDevice: device.copyWith(bondState: BondState.none),
          errorMessage:
              'Pairing timed out. Ensure ESP32 is in pairing mode and tap Reconnect.',
        );
      }
    });
  }

  Future<void> _connectHid(HidDevice device) async {
    try {
      await _repo.connectHid(device.address);
      // Give Android's HidHost ~1s to establish the profile link before checking
      await Future.delayed(const Duration(seconds: 1));
      final connected = await _repo.isDeviceConnected(device.address);
      state = state.copyWith(
        savedDevice: device.copyWith(
          bondState: BondState.bonded,
          isConnected: connected,
        ),
        isConnecting: false,
      );
    } catch (e) {
      state = state.copyWith(
        savedDevice: device.copyWith(
          bondState: BondState.bonded,
          isConnected: false,
        ),
        isConnecting: false,
        errorMessage: 'Bonded, waiting for ESP32 HID connection...',
      );
    }
  }

  Future<void> reconnect() async {
    final device = state.savedDevice;
    if (device == null) return;

    state = state.copyWith(isConnecting: true, clearError: true);

    if (device.bondState != BondState.bonded) {
      await selectAndBondDevice(device);
      return;
    }

    await _connectHid(device);
    _startConnectionMonitor();
  }

  Future<void> forgetDevice() async {
    final device = state.savedDevice;
    if (device == null) return;

    _connectionMonitorTimer?.cancel();
    await _repo.disconnectGatt(device.address);
    await _repo.removeBond(device.address);
    await _repo.clearSavedDevice();

    state = state.copyWith(clearSavedDevice: true, clearError: true);
  }

  void _startConnectionMonitor() {
    _connectionMonitorTimer?.cancel();
    _connectionMonitorTimer = Timer.periodic(const Duration(seconds: 2), (
      _,
    ) async {
      final device = state.savedDevice;
      if (device == null) return;

      final actualBond = await _repo.getBondState(device.address);
      final connected = await _repo.isDeviceConnected(device.address);

      // If OS just finished bonding (e.g. while passkey dialog was focused), persist & attach HID
      if (actualBond == BondState.bonded &&
          device.bondState != BondState.bonded) {
        final bondedDev = device.copyWith(
          bondState: BondState.bonded,
          isConnected: connected,
        );
        await _repo.saveDevice(bondedDev);
        await _repo.connectHid(device.address);
        state = state.copyWith(
          savedDevice: bondedDev,
          isConnecting: false,
          clearError: true,
        );
        return;
      }

      if (actualBond != device.bondState || connected != device.isConnected) {
        state = state.copyWith(
          savedDevice: device.copyWith(
            bondState: actualBond,
            isConnected: connected,
          ),
          isConnecting: actualBond == BondState.bonding,
          clearError: actualBond == BondState.bonded,
        );
      }
    });
  }

  @override
  void dispose() {
    _bondSub?.cancel();
    _scanSub?.cancel();
    _adapterSub?.cancel();
    _connectionMonitorTimer?.cancel();
    super.dispose();
  }
}
