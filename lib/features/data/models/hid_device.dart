enum BondState {
  none,
  bonding,
  bonded,
  unknown;

  static BondState fromNative(String? value) {
    switch (value) {
      case 'none':
        return BondState.none;
      case 'bonding':
        return BondState.bonding;
      case 'bonded':
        return BondState.bonded;
      default:
        return BondState.unknown;
    }
  }
}

class BondEvent {
  final String address;
  final BondState state;
  final BondState previous;
  final int? reason;

  const BondEvent({
    required this.address,
    required this.state,
    required this.previous,
    this.reason,
  });

  factory BondEvent.fromMap(Map<dynamic, dynamic> map) {
    return BondEvent(
      address: map['address'] as String? ?? '',
      state: BondState.fromNative(map['state'] as String?),
      previous: BondState.fromNative(map['previous'] as String?),
      reason: map['reason'] as int?,
    );
  }
}

class BatteryLevelEvent {
  final String address;
  final int? level;
  final String? error;

  const BatteryLevelEvent({required this.address, this.level, this.error});

  factory BatteryLevelEvent.fromMap(Map<dynamic, dynamic> map) {
    return BatteryLevelEvent(
      address: map['address'] as String? ?? '',
      level: map['level'] as int?,
      error: map['error'] as String?,
    );
  }
}

class HidDevice {
  final String name;
  final String address;
  final int? rssi;
  final BondState bondState;
  final bool isConnected;

  const HidDevice({
    required this.name,
    required this.address,
    this.rssi,
    this.bondState = BondState.none,
    this.isConnected = false,
  });

  HidDevice copyWith({
    String? name,
    String? address,
    int? rssi,
    BondState? bondState,
    bool? isConnected,
  }) {
    return HidDevice(
      name: name ?? this.name,
      address: address ?? this.address,
      rssi: rssi ?? this.rssi,
      bondState: bondState ?? this.bondState,
      isConnected: isConnected ?? this.isConnected,
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'address': address};

  factory HidDevice.fromJson(Map<String, dynamic> json) => HidDevice(
    name: (json['name'] as String?)?.isNotEmpty == true
        ? json['name'] as String
        : 'ESP32 HID Remote',
    address: json['address'] as String,
  );
}
