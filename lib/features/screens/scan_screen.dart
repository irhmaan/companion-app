import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/bluetooth_provider.dart';

class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bluetoothControllerProvider);
    final controller = ref.read(bluetoothControllerProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      appBar: AppBar(
        backgroundColor: const Color(0xFF050505),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Scan for ESP32'),
        actions: [
          if (state.isScanning)
            TextButton(
              onPressed: () => controller.stopScan(),
              child: const Text(
                'Stop',
                style: TextStyle(color: Colors.white70),
              ),
            )
          else
            TextButton(
              onPressed: () => controller.startScan(),
              child: const Text(
                'Rescan',
                style: TextStyle(color: Color(0xFF3B82F6)),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state.isScanning)
              const LinearProgressIndicator(
                backgroundColor: Color(0xFF1A1A1A),
                color: Color(0xFF3B82F6),
              ),
            const SizedBox(height: 12),
            Text(
              state.isScanning
                  ? 'Searching for nearby BLE HID devices...'
                  : 'Select your ESP32 to initiate passkey bonding',
              style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: state.discoveredDevices.isEmpty
                  ? const Center(
                      child: Text(
                        'No devices found yet.\nMake sure your ESP32 is advertising.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    )
                  : ListView.separated(
                      itemCount: state.discoveredDevices.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final device = state.discoveredDevices[index];
                        return ListTile(
                          tileColor: const Color(0xFF0F0F0F),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: Color(0xFF1F1F1F)),
                          ),
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0E1D33),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.bluetooth_searching,
                              color: Color(0xFF3B82F6),
                            ),
                          ),
                          title: Text(
                            device.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${device.address}  •  ${device.rssi ?? '-'} dBm',
                            style: const TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 12,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Color(0xFF6B7280),
                          ),
                          onTap: () {
                            controller.selectAndBondDevice(device);
                            context.pop();
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
