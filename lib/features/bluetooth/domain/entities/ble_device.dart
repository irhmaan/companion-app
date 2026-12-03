class BleDevice {
  final String id;
  final String name;
  final int? rssi;

  final List<String> advertisedServiceUuids;

  final bool isConnectable;

  final List<int> manufacturerData;

  final DateTime lastSeen;

  const BleDevice({
    required this.id,
    required this.name,
    this.rssi,
    this.advertisedServiceUuids = const [],
    this.isConnectable = true,
    this.manufacturerData = const [],
    required this.lastSeen,
  });

  BleDevice copyWith({
    String? id,
    String? name,
    int? rssi,
    List<String>? advertisedServiceUuids,
    bool? isConnectable,
    List<int>? manufacturerData,
    DateTime? lastSeen,
  }) {
    return BleDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      rssi: rssi ?? this.rssi,
      advertisedServiceUuids:
          advertisedServiceUuids ?? this.advertisedServiceUuids,
      isConnectable: isConnectable ?? this.isConnectable,
      manufacturerData: manufacturerData ?? this.manufacturerData,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  @override
  String toString() {
    return 'BleDevice('
        'id: $id, '
        'name: $name, '
        'rssi: $rssi'
        ')';
  }
}
