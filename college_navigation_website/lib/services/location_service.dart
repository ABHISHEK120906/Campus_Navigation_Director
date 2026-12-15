import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/location_model.dart';

/// Manages offline campus data loaded from `assets/data/locations.json`.
class LocationService extends ChangeNotifier {
  static const String assetPath = 'assets/data/locations.json';

  static const Map<String, ({String id, double lat, double lng})>
      verifiedBuildingCoords = {
    'D Wing': (id: 'bld_d_wing', lat: 18.675210, lng: 73.892604),
    'A Wing': (id: 'bld_a_wing', lat: 18.675001, lng: 73.892382),
    'Design Building': (id: 'bld_design', lat: 18.674662, lng: 73.891744),
    'H Wing': (id: 'bld_h_wing', lat: 18.675624, lng: 73.892328),
  };

  List<LocationModel> _locations = const [];
  bool _isLoading = false;
  String? _error;

  List<LocationModel> get allLocations => _locations;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isReady => !_isLoading && _error == null && _locations.isNotEmpty;

  List<LocationModel> get buildings =>
      _locations.where((l) => l.isBuilding).toList(growable: false);

  List<LocationModel> get rooms =>
      _locations.where((l) => !l.isBuilding).toList(growable: false);

  List<String> get categories {
    const preferredOrder = [
      'Buildings',
      'Classrooms',
      'Laboratories',
      'Tutorial Rooms',
      'Other Campus Facilities',
    ];
    final present = _locations.map((e) => e.category).toSet();
    final ordered = preferredOrder.where(present.contains).toList();
    for (final c in present) {
      if (!ordered.contains(c)) ordered.add(c);
    }
    return ordered;
  }

  List<String> get buildingNames {
    const preferredOrder = [
      'A Wing',
      'D Wing',
      'H Wing',
      'Design Building',
      'E Building',
      'B Wing',
      'F Wing',
    ];
    final present = _locations.map((e) => e.building).toSet();
    final ordered = preferredOrder.where(present.contains).toList();
    for (final b in present) {
      if (!ordered.contains(b)) ordered.add(b);
    }
    return ordered;
  }

  Future<void> loadFromAssets() async {
    if (_isLoading || _locations.isNotEmpty) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final raw = await rootBundle.loadString(assetPath);
      loadFromJsonString(raw);
    } catch (e) {
      _error = 'Failed to load campus dataset: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Synchronous parser used both after asset loading and in unit tests.
  void loadFromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    _locations = decoded
        .map((item) => LocationModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  List<LocationModel> searchLocations({
    String query = '',
    String? category,
    String? building,
  }) {
    final q = query.trim().toLowerCase();
    final qCompact = q.replaceAll(RegExp(r'[\s\-_]'), '');

    return _locations.where((loc) {
      if (category != null && category.isNotEmpty && loc.category != category) {
        return false;
      }
      if (building != null && building.isNotEmpty && loc.building != building) {
        return false;
      }
      if (q.isEmpty) return true;

      final fields = [
        loc.name,
        loc.room ?? '',
        loc.building,
        loc.floor,
        loc.category,
        loc.description,
        loc.qrCodeId,
      ];
      for (final field in fields) {
        final f = field.toLowerCase();
        if (f.contains(q)) return true;
        if (qCompact.isNotEmpty &&
            f.replaceAll(RegExp(r'[\s\-_]'), '').contains(qCompact)) {
          return true;
        }
      }
      return false;
    }).toList(growable: false);
  }

  LocationModel? findById(String id) {
    for (final loc in _locations) {
      if (loc.id == id) return loc;
    }
    return null;
  }

  /// Resolves a scanned QR code payload to a campus [LocationModel].
  /// Supports exact `qr_code_id` (e.g. `MITAOE-RM-D-302A`), `id`, or room number (`D-302A`).
  LocationModel? findByQrCode(String rawPayload) {
    final trimmed = rawPayload.trim();
    if (trimmed.isEmpty) return null;
    final normalized = trimmed.toUpperCase();

    for (final loc in _locations) {
      if (loc.qrCodeId.toUpperCase() == normalized) return loc;
    }
    for (final loc in _locations) {
      if (loc.id.toUpperCase() == normalized) return loc;
      if (loc.room != null && loc.room!.toUpperCase() == normalized) {
        return loc;
      }
    }
    return null;
  }

  List<LocationModel> roomsForBuilding(String buildingName) {
    return _locations
        .where((loc) => !loc.isBuilding && loc.building == buildingName)
        .toList(growable: false);
  }

  Map<String, int> categoryCounts() {
    final counts = <String, int>{};
    for (final loc in _locations) {
      counts[loc.category] = (counts[loc.category] ?? 0) + 1;
    }
    return counts;
  }

  MapTargetResolution resolveMapTarget(LocationModel location) {
    if (location.requiresDesignEntrance) {
      final design = verifiedBuildingCoords['Design Building']!;
      return MapTargetResolution(
        hasVerifiedCoordinates: true,
        viaDesignBuilding: true,
        targetBuildingId: design.id,
        targetBuildingName: 'Design Building (Entrance to E Building)',
        latitude: design.lat,
        longitude: design.lng,
        entranceInstruction:
            'IMPORTANT: E Building can only be accessed through Design Building. Navigate to Design Building (${design.lat.toStringAsFixed(6)}, ${design.lng.toStringAsFixed(6)}) and enter from there.',
      );
    }

    final verified = verifiedBuildingCoords[location.building];
    if (verified != null) {
      final isDesignItself = location.building == 'Design Building';
      return MapTargetResolution(
        hasVerifiedCoordinates: true,
        viaDesignBuilding: false,
        targetBuildingId: verified.id,
        targetBuildingName: location.building,
        latitude: verified.lat,
        longitude: verified.lng,
        entranceInstruction: isDesignItself
            ? 'Verified campus coordinates for Design Building. Note: Design Building also provides the sole entrance to E Building.'
            : location.isBuilding
                ? 'Verified campus GPS coordinates for ${location.building}.'
                : 'Located in ${location.building}${location.floor.isNotEmpty ? ' (${location.floor})' : ''}. Map pin points to ${location.building}.',
      );
    }

    return MapTargetResolution(
      hasVerifiedCoordinates: false,
      viaDesignBuilding: false,
      targetBuildingId: null,
      targetBuildingName: location.building,
      latitude: null,
      longitude: null,
      entranceInstruction:
          '${location.building} does not have verified GPS coordinates in the campus dataset. No map marker is displayed for this wing.',
    );
  }
}

