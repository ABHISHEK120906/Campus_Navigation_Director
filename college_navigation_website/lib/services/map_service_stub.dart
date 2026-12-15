import 'package:material_ui/material_ui.dart';

/// Status values emitted by the Google Maps JavaScript API loader.
enum CampusMapStatus {
  idle,
  loading,
  ready,
  unconfigured,
  authError,
  loadError,
}

CampusMapStatus parseCampusMapStatus(String raw) {
  switch (raw) {
    case 'loading':
      return CampusMapStatus.loading;
    case 'ready':
      return CampusMapStatus.ready;
    case 'unconfigured':
      return CampusMapStatus.unconfigured;
    case 'auth_error':
      return CampusMapStatus.authError;
    case 'load_error':
      return CampusMapStatus.loadError;
    default:
      return CampusMapStatus.idle;
  }
}

/// Platform-agnostic map controller stub (used when running unit/widget tests on VM).
class CampusMapService {
  CampusMapStatus get status => CampusMapStatus.unconfigured;
  bool get isConfigured => false;

  void registerCallbacks({
    required void Function(CampusMapStatus status, String message) onStatus,
    required void Function(String buildingId) onMarkerClick,
  }) {}

  void focusBuilding(String buildingId, {bool viaDesignForE = false}) {}

  void resetCenter() {}

  Widget buildMapView() {
    return const Center(
      child: Text('Google Maps Web view is available when running in a browser.'),
    );
  }
}
