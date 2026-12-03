import 'gatt_characteristic.dart';

class GattService {
  final String uuid;
  final bool isPrimary;
  final List<GattCharacteristic> characteristics;

  const GattService({
    required this.uuid,
    required this.isPrimary,
    required this.characteristics,
  });
}
