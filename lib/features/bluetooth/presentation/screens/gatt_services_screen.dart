import 'package:blue_connect/features/bluetooth/presentation/providers/ble_gatt_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/gatt_characteristic.dart';
import '../../domain/entities/gatt_service.dart';

class GattServicesScreen extends ConsumerStatefulWidget {
  final String deviceId;
  final String deviceName;

  const GattServicesScreen({
    super.key,
    required this.deviceId,
    required this.deviceName,
  });

  @override
  ConsumerState<GattServicesScreen> createState() => _GattServicesScreenState();
}

class _GattServicesScreenState extends ConsumerState<GattServicesScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(bleGattProvider.notifier).discover(widget.deviceId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bleGattProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('GATT Services'),
        actions: [
          IconButton(
            tooltip: 'Refresh services',
            onPressed: state.isDiscovering
                ? null
                : () => ref
                      .read(bleGattProvider.notifier)
                      .discover(widget.deviceId),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.bluetooth_connected),
            title: Text(widget.deviceName),
            subtitle: Text(widget.deviceId),
          ),
          const Divider(height: 1),
          Expanded(child: _buildContent(state)),
        ],
      ),
    );
  }

  Widget _buildContent(BleGattState state) {
    if (state.isDiscovering && state.services.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Discovering GATT services...'),
          ],
        ),
      );
    }

    if (state.errorMessage != null && state.services.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(state.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => ref
                    .read(bleGattProvider.notifier)
                    .discover(widget.deviceId),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state.services.isEmpty) {
      return const Center(child: Text('No GATT services found.'));
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(bleGattProvider.notifier).discover(widget.deviceId),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(
            '${state.services.length} services discovered',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          for (final service in state.services) _ServiceTile(service: service),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final GattService service;

  const _ServiceTile({required this.service});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: const Icon(Icons.account_tree_outlined),
        title: Text(service.uuid),
        subtitle: Text(
          '${service.characteristics.length} characteristics'
          ' • ${service.isPrimary ? "Primary" : "Secondary"}',
        ),
        children: [
          if (service.characteristics.isEmpty)
            const ListTile(title: Text('No characteristics')),
          for (final characteristic in service.characteristics)
            _CharacteristicTile(characteristic: characteristic),
        ],
      ),
    );
  }
}

class _CharacteristicTile extends StatelessWidget {
  final GattCharacteristic characteristic;

  const _CharacteristicTile({required this.characteristic});

  @override
  Widget build(BuildContext context) {
    final operations = <String>[
      if (characteristic.canRead) 'Read',
      if (characteristic.canWrite) 'Write',
      if (characteristic.canWriteWithoutResponse) 'Write Without Response',
      if (characteristic.canNotify) 'Notify',
      if (characteristic.canIndicate) 'Indicate',
    ];

    return ListTile(
      dense: true,
      leading: const Icon(Icons.tune),
      title: Text(characteristic.uuid),
      subtitle: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: operations.isEmpty
            ? [const Chip(label: Text('No supported operations'))]
            : operations
                  .map((operation) => Chip(label: Text(operation)))
                  .toList(),
      ),
    );
  }
}
