class BleService {
  final String uuid;
  final List<BleCharacteristic> characteristics;
  final bool isPrimary;

  const BleService({
    required this.uuid,
    required this.characteristics,
    this.isPrimary = true,
  });
}

class BleCharacteristic {
  final String uuid;
  final String serviceUuid;

  final bool canRead;
  final bool canWrite;
  final bool canWriteWithoutResponse;
  final bool canNotify;
  final bool canIndicate;

  const BleCharacteristic({
    required this.uuid,
    required this.serviceUuid,
    this.canRead = false,
    this.canWrite = false,
    this.canWriteWithoutResponse = false,
    this.canNotify = false,
    this.canIndicate = false,
  });
}
