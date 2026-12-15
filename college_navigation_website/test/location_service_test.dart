import 'dart:io';

import 'package:college_navigation_website/services/location_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocationService dataset verification', () {
    late LocationService service;

    setUp(() {
      service = LocationService();
      final jsonText = File('assets/data/locations.json').readAsStringSync();
      service.loadFromJsonString(jsonText);
    });

    tearDown(() => service.dispose());

    test('contains 5 buildings, 138 rooms, and 143 total unique records', () {
      expect(service.buildings.length, 5);
      expect(service.rooms.length, 138);
      expect(service.allLocations.length, 143);

      final ids = service.allLocations.map((l) => l.id).toSet();
      final qrs = service.allLocations.map((l) => l.qrCodeId).toSet();
      final rooms = service.rooms.map((l) => l.room).toSet();

      expect(ids.length, 143);
      expect(qrs.length, 143);
      expect(rooms.length, 138);
    });

    test('only verified buildings carry GPS coordinates', () {
      final withCoords =
          service.allLocations.where((l) => l.hasDirectCoordinates).toList();
      expect(withCoords.length, 4);

      final dWing = service.findById('bld_d_wing')!;
      expect(dWing.latitude, 18.675210);
      expect(dWing.longitude, 73.892604);

      final aWing = service.findById('bld_a_wing')!;
      expect(aWing.latitude, 18.675001);
      expect(aWing.longitude, 73.892382);

      final design = service.findById('bld_design')!;
      expect(design.latitude, 18.674662);
      expect(design.longitude, 73.891744);

      final hWing = service.findById('bld_h_wing')!;
      expect(hWing.latitude, 18.675624);
      expect(hWing.longitude, 73.892328);

      final eBuilding = service.findById('bld_e_building')!;
      expect(eBuilding.hasDirectCoordinates, isFalse);
    });

    test('enforces E Building entrance rule and leaves B/F Wings unmapped', () {
      final eBuilding = service.findById('bld_e_building')!;
      final eResolution = service.resolveMapTarget(eBuilding);
      expect(eResolution.hasVerifiedCoordinates, isTrue);
      expect(eResolution.viaDesignBuilding, isTrue);
      expect(eResolution.targetBuildingId, 'bld_design');
      expect(eResolution.latitude, 18.674662);
      expect(eResolution.longitude, 73.891744);

      final eRoom = service.findByQrCode('MITAOE-RM-E-001')!;
      final eRoomResolution = service.resolveMapTarget(eRoom);
      expect(eRoomResolution.viaDesignBuilding, isTrue);
      expect(eRoomResolution.targetBuildingId, 'bld_design');

      final bRoom = service.findByQrCode('MITAOE-RM-B-001')!;
      final bResolution = service.resolveMapTarget(bRoom);
      expect(bResolution.hasVerifiedCoordinates, isFalse);
      expect(bResolution.latitude, isNull);

      final fRoom = service.findByQrCode('MITAOE-RM-F-004')!;
      final fResolution = service.resolveMapTarget(fRoom);
      expect(fResolution.hasVerifiedCoordinates, isFalse);
      expect(fResolution.longitude, isNull);
    });

    test('supports search by room, building, category and QR lookup', () {
      expect(
        service.searchLocations(query: 'D-302A').map((e) => e.room),
        contains('D-302A'),
      );
      expect(
        service.searchLocations(category: 'Laboratories').length,
        72,
      );
      expect(
        service.searchLocations(building: 'B Wing').length,
        7,
      );
      expect(service.findByQrCode('MITAOE-RM-HBM-12')?.room, 'HBM-12');
      expect(service.findByQrCode('UNKNOWN-999'), isNull);
    });
  });
}

