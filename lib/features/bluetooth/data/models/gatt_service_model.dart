import '../../domain/entities/gatt_service.dart';
import 'gatt_characteristic_model.dart';

class GattServiceModel {
  final String uuid;
  final bool isPrimary;
  final List<GattCharacteristicModel> characteristics;

  const GattServiceModel({
    required this.uuid,
    required this.isPrimary,
    required this.characteristics,
  });

  GattService toEntity() {
    return GattService(
      uuid: uuid,
      isPrimary: isPrimary,
      characteristics: characteristics
          .map((characteristic) => characteristic.toEntity())
          .toList(),
    );
  }
}
