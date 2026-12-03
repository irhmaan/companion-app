import 'package:blue_connect/core/utils/logger.dart';
import 'package:blue_connect/features/bluetooth/presentation/providers/ble_scanner_provider.dart';
import 'package:blue_connect/features/bluetooth/presentation/widgets/device_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/ble_initialization_provider.dart';
import '../providers/ble_providers.dart';

import '../../domain/entities/ble_enums.dart';

class DeviceScanScreen extends ConsumerStatefulWidget {
  const DeviceScanScreen({super.key});

  @override
  ConsumerState<DeviceScanScreen> createState() => _DeviceScanScreenState();
}

class _DeviceScanScreenState extends ConsumerState<DeviceScanScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(bleInitializationProvider.notifier).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final initialization = ref.watch(bleInitializationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('BLE Devices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reinitialize Bluetooth',
            onPressed: () {
              ref.read(bleInitializationProvider.notifier).initialize();
            },
          ),
        ],
      ),
      body: initialization.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ErrorView(
          message: error.toString(),
          onRetry: () {
            ref.read(bleInitializationProvider.notifier).initialize();
          },
        ),
        data: (result) {
          if (result.hasConnectedBondedDevice) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;

              context.goNamed(
                'device-connection',
                pathParameters: {'deviceId': result.connectedBondedDeviceId!},
              );
            });

            return const Center(child: CircularProgressIndicator());
          }

          return const _ScannerView();
        },
      ),
    );
  }
}

class _ScannerView extends ConsumerWidget {
  const _ScannerView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adapterState = ref.watch(bleAdapterStateProvider);
    final scannerState = ref.watch(bleScannerProvider);

    final scanner = ref.read(bleScannerProvider.notifier);

    return adapterState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _ErrorView(
        message: error.toString(),
        onRetry: () {
          ref.invalidate(bleAdapterStateProvider);
        },
      ),
      data: (adapter) {
        final bluetoothEnabled = adapter == BleAdapterState.poweredOn;

        return Column(
          children: [
            _AdapterStatus(state: adapter),

            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                onChanged: scanner.updateNameFilter,
                decoration: InputDecoration(
                  hintText: 'Search device name or ID',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: scannerState.nameFilter.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            scanner.updateNameFilter('');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: bluetoothEnabled
                      ? () {
                          if (scannerState.isScanning) {
                            scanner.stopScan();
                          } else {
                            scanner.startScan();
                          }
                        }
                      : null,
                  icon: Icon(
                    scannerState.isScanning
                        ? Icons.stop
                        : Icons.bluetooth_searching,
                  ),
                  label: Text(
                    scannerState.isScanning
                        ? 'Stop scanning'
                        : 'Start scanning',
                  ),
                ),
              ),
            ),

            if (scannerState.errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  scannerState.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Discovered devices',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text('${scannerState.filteredDevices.length} devices'),
                ],
              ),
            ),

            const Divider(),

            Expanded(
              child: scannerState.filteredDevices.isEmpty
                  ? _EmptyDevicesView(isScanning: scannerState.isScanning)
                  : ListView.builder(
                      itemCount: scannerState.filteredDevices.length,
                      itemBuilder: (context, index) {
                        final device = scannerState.filteredDevices[index];

                        return DeviceTile(
                          device: device,
                          onTap: device.isConnectable
                              ? () async {
                                  // Connection functionality comes next.
                                  await ref
                                      .read(bleScannerProvider.notifier)
                                      .stopScan();

                                  if (!context.mounted) return;

                                  context.pushNamed(
                                    'device-connection',
                                    pathParameters: {'deviceId': device.id},
                                  );
                                }
                              : null,
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _AdapterStatus extends StatelessWidget {
  final BleAdapterState state;

  const _AdapterStatus({required this.state});

  @override
  Widget build(BuildContext context) {
    final enabled = state == BleAdapterState.poweredOn;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: enabled
          ? Colors.green.withValues(alpha: 0.08)
          : Colors.orange.withValues(alpha: 0.08),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
            color: enabled ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 10),
          Text(enabled ? 'Bluetooth is enabled' : 'Bluetooth: ${state.name}'),
        ],
      ),
    );
  }
}

class _EmptyDevicesView extends StatelessWidget {
  final bool isScanning;

  const _EmptyDevicesView({required this.isScanning});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isScanning ? Icons.bluetooth_searching : Icons.bluetooth_disabled,
            size: 52,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(
            isScanning
                ? 'Searching for BLE devices...'
                : 'No devices discovered yet',
          ),
          if (!isScanning)
            const Text(
              'Press Start scanning to discover devices.',
              style: TextStyle(color: Colors.grey),
            ),
        ],
      ),
    );
  }
}

class _InitializeView extends StatelessWidget {
  final VoidCallback onInitialize;

  const _InitializeView({required this.onInitialize});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton.icon(
        onPressed: onInitialize,
        icon: const Icon(Icons.bluetooth),
        label: const Text('Initialize Bluetooth'),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
