import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/ble_connection.dart';
import '../providers/ble_connection_provider.dart';
import '../providers/ble_bond_provider.dart';
import '../../domain/entities/ble_bond.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class DeviceConnectionScreen extends ConsumerStatefulWidget {
  final String deviceId;

  const DeviceConnectionScreen({super.key, required this.deviceId});

  @override
  ConsumerState<DeviceConnectionScreen> createState() =>
      _DeviceConnectionScreenState();
}

class _DeviceConnectionScreenState
    extends ConsumerState<DeviceConnectionScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(bleConnectionProvider.notifier).connect(widget.deviceId);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Reconstruct the device directly using its Bluetooth ID.
    final bluetoothDevice = BluetoothDevice.fromId(widget.deviceId);

    final deviceName = bluetoothDevice.platformName.isNotEmpty
        ? bluetoothDevice.platformName
        : 'Unknown device';

    final connection = ref.watch(bleConnectionProvider);

    final bond = ref.watch(bleBondProvider(widget.deviceId));

    final isCurrentDevice = connection.deviceId == widget.deviceId;

    final state = isCurrentDevice
        ? connection.state
        : BleConnectionState.disconnected;

    return Scaffold(
      appBar: AppBar(title: const Text('Device Connection')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),

            Icon(
              Icons.bluetooth,
              size: 80,
              color: state == BleConnectionState.connected
                  ? Colors.green
                  : Theme.of(context).colorScheme.primary,
            ),

            const SizedBox(height: 20),

            Text(
              deviceName,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(widget.deviceId, style: Theme.of(context).textTheme.bodySmall),

            const SizedBox(height: 30),

            _Connectionstate(
              state: state,
              id: widget.deviceId,
              name: deviceName,
            ),

            const SizedBox(height: 16),

            _BondSection(
              bond: bond,
              isConnected: state == BleConnectionState.connected,
              onPair: () {
                ref
                    .read(bleBondProvider(widget.deviceId).notifier)
                    .createBond();
              },
            ),

            const SizedBox(height: 20),

            if (connection.errorMessage != null && isCurrentDevice)
              Text(
                connection.errorMessage!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),

            const Spacer(),

            if (state == BleConnectionState.connected)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    await ref.read(bleConnectionProvider.notifier).disconnect();
                  },
                  icon: const Icon(Icons.bluetooth_disabled),
                  label: const Text('Disconnect'),
                ),
              ),

            if (state == BleConnectionState.disconnected)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    ref
                        .read(bleConnectionProvider.notifier)
                        .connect(widget.deviceId);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry Connection'),
                ),
              ),

            if (state == BleConnectionState.connecting ||
                state == BleConnectionState.disconnecting)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: CircularProgressIndicator(),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Connectionstate extends StatelessWidget {
  final BleConnectionState state;
  final String id;
  final String name;
  const _Connectionstate({
    required this.state,
    required this.id,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color color;

    switch (state) {
      case BleConnectionState.disconnected:
        label = 'Disconnected';
        color = Colors.grey;
        break;
      case BleConnectionState.ready:
        label = 'Ready';
        color = Colors.blue;
        break;
      case BleConnectionState.connecting:
        label = 'Connecting...';
        color = Colors.orange;
        break;
      case BleConnectionState.connected:
        label = 'Connected';
        color = Colors.green;
        break;
      case BleConnectionState.disconnecting:
        label = 'Disconnecting...';
        color = Colors.orange;
        break;
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.circle, size: 12, color: color),
            const SizedBox(width: 10),
            Text(label, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        // SizedBox(height: 5),
        // Row(
        //   mainAxisAlignment: MainAxisAlignment.center,
        //   children: [
        //     FilledButton.icon(
        //       onPressed: () {
        //         if (!context.mounted) return;

        //         context.pushNamed(
        //           'gatt-services-screen',
        //           pathParameters: {'deviceId': id, 'deviceName': name},
        //         );
        //       },
        //       icon: const Icon(Icons.account_tree),
        //       label: const Text('Discover GATT Services'),
        //     ),
        //   ],
        // ),
      ],
    );
  }
}

class _BondSection extends StatelessWidget {
  final BleBondState bond;
  final bool isConnected;
  final VoidCallback onPair;

  const _BondSection({
    required this.bond,
    required this.isConnected,
    required this.onPair,
  });

  @override
  Widget build(BuildContext context) {
    final status = bond.status;

    late final String label;
    late final Color color;
    late final IconData icon;

    switch (status) {
      case BleBondStatus.unknown:
        label = 'Checking bond status...';
        color = Colors.grey;
        icon = Icons.bluetooth_searching;

      case BleBondStatus.notBonded:
        label = 'Not paired';
        color = Colors.orange;
        icon = Icons.bluetooth_disabled;

      case BleBondStatus.bonding:
        label = 'Pairing...';
        color = Colors.orange;
        icon = Icons.bluetooth_searching;

      case BleBondStatus.bonded:
        label = 'Bonded';
        color = Colors.green;
        icon = Icons.verified;
    }

    final isBusy = bond.isRequesting || status == BleBondStatus.bonding;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bluetooth Bonding',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ],
            ),

            if (bond.errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                bond.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ],

            if (status != BleBondStatus.bonded) ...[
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isConnected && !isBusy ? onPair : null,
                  icon: isBusy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.bluetooth),
                  label: Text(isBusy ? 'Pairing...' : 'Pair Device'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
