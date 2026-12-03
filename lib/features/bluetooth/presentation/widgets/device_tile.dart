import 'package:blue_connect/features/bluetooth/domain/entities/ble_device.dart';
import 'package:flutter/material.dart';

class DeviceTile extends StatelessWidget {
  final BleDevice device;
  final VoidCallback? onTap;

  const DeviceTile({super.key, required this.device, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Icon(
            Icons.bluetooth,
            color: device.isConnectable ? Colors.blue : Colors.grey,
          ),
        ),
        title: Text(device.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(device.id, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.signal_cellular_alt, size: 15),
                const SizedBox(width: 4),
                Text('${device.rssi ?? "--"} dBm'),
                const SizedBox(width: 12),
                if (device.advertisedServiceUuids.isNotEmpty)
                  const Text(
                    'Services advertised',
                    style: TextStyle(fontSize: 11),
                  ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
