/// Data model representing a campus building, classroom, laboratory,
/// tutorial room, or campus facility loaded from `assets/data/locations.json`.
class LocationModel {
  const LocationModel({
    required this.id,
    required this.name,
    required this.category,
    required this.building,
    required this.floor,
    required this.room,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.qrCodeId,
  });

  final String id;
  final String name;
  final String category;
  final String building;
  final String floor;
  final String? room;
  final double? latitude;
  final double? longitude;
  final String description;
  final String qrCodeId;

  bool get isBuilding => category == 'Buildings';

  bool get hasDirectCoordinates => latitude != null && longitude != null;

  bool get requiresDesignEntrance =>
      building == 'E Building' || id == 'bld_e_building';

  bool get hasUnverifiedCoordinates =>
      building == 'B Wing' || building == 'F Wing';

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      building: json['building'] as String,
      floor: (json['floor'] as String?) ?? '',
      room: json['room'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      description: (json['description'] as String?) ?? '',
      qrCodeId: json['qr_code_id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'building': building,
      'floor': floor,
      'room': room,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'qr_code_id': qrCodeId,
    };
  }
}

/// Resolved map navigation target for any [LocationModel].
/// Never invents fake coordinates: B Wing and F Wing return `hasVerifiedCoordinates = false`,
/// while E Building resolves to Design Building's verified entrance with [viaDesignBuilding] = true.
class MapTargetResolution {
  const MapTargetResolution({
    required this.hasVerifiedCoordinates,
    required this.viaDesignBuilding,
    required this.targetBuildingId,
    required this.targetBuildingName,
    required this.latitude,
    required this.longitude,
    required this.entranceInstruction,
  });

  final bool hasVerifiedCoordinates;
  final bool viaDesignBuilding;
  final String? targetBuildingId;
  final String targetBuildingName;
  final double? latitude;
  final double? longitude;
  final String entranceInstruction;
}

