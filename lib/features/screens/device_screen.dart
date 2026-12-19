import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/models/hid_device.dart';
import '../providers/bluetooth_provider.dart';

class DeviceScreen extends ConsumerWidget {
  const DeviceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bluetoothControllerProvider);
    final controller = ref.read(bluetoothControllerProvider.notifier);
    final device = state.savedDevice;

    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A0A),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF1F1F1F)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Row: "ESP32 Remote" + "Bluetooth enabled" pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'ESP32 Remote',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    _StatusPill(
                      label: state.isBluetoothEnabled
                          ? 'Bluetooth enabled'
                          : 'Bluetooth off',
                      textColor: state.isBluetoothEnabled
                          ? const Color(0xFF2EE56B)
                          : const Color(0xFFFF6B4A),
                      bgColor: state.isBluetoothEnabled
                          ? const Color(0xFF0E2918)
                          : const Color(0xFF2E140E),
                    ),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18.0),
                  child: Divider(color: Color(0xFF1C1C1C), height: 1),
                ),

                // Top Section: SAVED DEVICE
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'SAVED DEVICE',
                      style: TextStyle(
                        color: Color(0xFF8E8E93),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    if (device != null)
                      GestureDetector(
                        onTap: () => controller.forgetDevice(),
                        child: const Text(
                          'Forget',
                          style: TextStyle(
                            color: Color(0xFF8E8E93),
                            fontSize: 12,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                if (state.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else if (device == null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF121212),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'No device connected',
                      style: TextStyle(color: Color(0xFF8E8E93), fontSize: 15),
                    ),
                  )
                else ...[
                  // Device Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E1D33),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.bluetooth,
                          color: Color(0xFF3B82F6),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              device.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              device.address,
                              style: const TextStyle(
                                color: Color(0xFF9CA3AF),
                                fontSize: 13,
                                fontFamily: 'monospace',
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              children: [
                                _StatusPill(
                                  label: device.bondState == BondState.bonded
                                      ? 'Bonded'
                                      : (device.bondState == BondState.bonding
                                            ? 'Bonding...'
                                            : 'Unbonded'),
                                  textColor:
                                      device.bondState == BondState.bonded
                                      ? const Color(0xFF2EE56B)
                                      : const Color(0xFFFBBF24),
                                  bgColor: device.bondState == BondState.bonded
                                      ? const Color(0xFF0E2918)
                                      : const Color(0xFF2B210B),
                                ),
                                _StatusPill(
                                  label: device.isConnected
                                      ? 'Connected'
                                      : 'Disconnected',
                                  textColor: device.isConnected
                                      ? const Color(0xFF2EE56B)
                                      : const Color(0xFFFF6B4A),
                                  bgColor: device.isConnected
                                      ? const Color(0xFF0E2918)
                                      : const Color(0xFF2E140E),
                                ),
                                if (device.bondState == BondState.bonded)
                                  _StatusPill(
                                    label: state.batteryLevel == null
                                        ? 'Battery unavailable'
                                        : 'Battery: ${state.batteryLevel}%',
                                    textColor: const Color(0xFF60A5FA),
                                    bgColor: const Color(0xFF0E1D33),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Reconnect Button
                  if (!device.isConnected)
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: state.isConnecting
                            ? null
                            : () => controller.reconnect(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF171717),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          state.isConnecting ? 'Connecting...' : 'Reconnect',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                ],

                if (state.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    state.errorMessage!,
                    style: const TextStyle(
                      color: Color(0xFFFF6B4A),
                      fontSize: 13,
                    ),
                  ),
                ],

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.0),
                  child: Divider(color: Color(0xFF1C1C1C), height: 1),
                ),

                // Bottom Section: Find another device
                const Text(
                  'Find another device',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Scan for nearby ESP32 HID devices.',
                  style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                ),
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: state.isBluetoothEnabled
                        ? () {
                            controller.startScan();
                            context.push('/scan');
                          }
                        : null,
                    icon: const Icon(Icons.radar, size: 20),
                    label: const Text(
                      'Scan for devices',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFF2A2A2A)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color textColor;
  final Color bgColor;

  const _StatusPill({
    required this.label,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
