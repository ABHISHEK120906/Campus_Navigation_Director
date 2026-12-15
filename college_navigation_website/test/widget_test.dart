import 'dart:io';

import 'package:college_navigation_website/app.dart';
import 'package:college_navigation_website/services/location_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  LocationService createLoadedService() {
    final service = LocationService();
    final raw = File('assets/data/locations.json').readAsStringSync();
    service.loadFromJsonString(raw);
    return service;
  }

  testWidgets('renders home, searches directory, and shows E Building rule',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final service = createLoadedService();
    addTearDown(service.dispose);

    await tester.pumpWidget(CollegeNavigationApp(locationService: service));
    await tester.pumpAndSettle();

    expect(find.text('MITAOE Campus Navigator'), findsOneWidget);
    expect(find.text('143'), findsOneWidget);
    expect(find.text('138'), findsOneWidget);

    // Navigate to Locations directory
    await tester.tap(find.text('Locations').first);
    await tester.pumpAndSettle();

    expect(find.text('Showing 143 of 143 locations'), findsOneWidget);

    // Search for E-001 (matches E-001 room and E Building summary) and open room details
    await tester.enterText(find.byType(TextField).first, 'E-001');
    await tester.pumpAndSettle();

    expect(find.text('Showing 2 of 143 locations'), findsOneWidget);
    await tester.tap(find.text('Class Rooms / Studio E-001'));
    await tester.pumpAndSettle();

    expect(
      find.text('Entrance Rule: Access Through Design Building Only'),
      findsOneWidget,
    );
    expect(find.text('MITAOE-RM-E-001'), findsOneWidget);

    // Navigate to QR Scanner and test valid & invalid QR IDs
    await tester.tap(find.text('QR Scanner').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('MITAOE-RM-D-302A'));
    await tester.pumpAndSettle();
    expect(find.text('Location Identified'), findsOneWidget);
    expect(find.text('Classroom D-302A'), findsWidgets);

    await tester.ensureVisible(find.text('INVALID-QR-TEST'));
    await tester.tap(find.text('INVALID-QR-TEST'));
    await tester.pumpAndSettle();
    expect(find.text('Unknown or Invalid QR Code'), findsOneWidget);
  });

  testWidgets('responsive mobile viewport renders without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final service = createLoadedService();
    addTearDown(service.dispose);

    await tester.pumpWidget(CollegeNavigationApp(locationService: service));
    await tester.pumpAndSettle();

    expect(find.text('MITAOE Campus Navigator'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Campus Map').last);
    await tester.pumpAndSettle();

    expect(find.text('Interactive Campus Map'), findsOneWidget);
    expect(find.text('Wings Without Verified GPS'), findsOneWidget);
  });
}
