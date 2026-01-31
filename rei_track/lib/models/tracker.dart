class Tracker {
  final String id;
  final String name;
  final String deviceId;
  final TrackerType type;
  final double? latitude;
  final double? longitude;
  final DateTime? lastSeen;
  final int? batteryLevel;
  final bool isOnline;

  Tracker({
    required this.id,
    required this.name,
    required this.deviceId,
    required this.type,
    this.latitude,
    this.longitude,
    this.lastSeen,
    this.batteryLevel,
    this.isOnline = false,
  });

  Tracker copyWith({
    String? id,
    String? name,
    String? deviceId,
    TrackerType? type,
    double? latitude,
    double? longitude,
    DateTime? lastSeen,
    int? batteryLevel,
    bool? isOnline,
  }) {
    return Tracker(
      id: id ?? this.id,
      name: name ?? this.name,
      deviceId: deviceId ?? this.deviceId,
      type: type ?? this.type,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      lastSeen: lastSeen ?? this.lastSeen,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'deviceId': deviceId,
    'type': type.name,
    'latitude': latitude,
    'longitude': longitude,
    'lastSeen': lastSeen?.toIso8601String(),
    'batteryLevel': batteryLevel,
    'isOnline': isOnline,
  };

  factory Tracker.fromJson(Map<String, dynamic> json) => Tracker(
    id: json['id'],
    name: json['name'],
    deviceId: json['deviceId'],
    type: TrackerType.values.firstWhere((e) => e.name == json['type']),
    latitude: json['latitude'],
    longitude: json['longitude'],
    lastSeen: json['lastSeen'] != null ? DateTime.parse(json['lastSeen']) : null,
    batteryLevel: json['batteryLevel'],
    isOnline: json['isOnline'] ?? false,
  );
}

enum TrackerType {
  phone,
  esp32,
  tag,
  other,
}

extension TrackerTypeExtension on TrackerType {
  String get displayName {
    switch (this) {
      case TrackerType.phone:
        return 'Telefon';
      case TrackerType.esp32:
        return 'ESP32';
      case TrackerType.tag:
        return 'Tag';
      case TrackerType.other:
        return 'Diğer';
    }
  }

  String get icon {
    switch (this) {
      case TrackerType.phone:
        return '📱';
      case TrackerType.esp32:
        return '🔌';
      case TrackerType.tag:
        return '🏷️';
      case TrackerType.other:
        return '📍';
    }
  }
}
