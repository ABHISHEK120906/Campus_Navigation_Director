import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import 'map_service_stub.dart' show CampusMapStatus, parseCampusMapStatus;

export 'map_service_stub.dart' show CampusMapStatus, parseCampusMapStatus;

@JS('campusMapsBridge.isConfigured')
external bool _jsIsConfigured();

@JS('campusMapsBridge.getStatus')
external String _jsGetStatus();

@JS('campusMapsBridge.registerCallbacks')
external void _jsRegisterCallbacks(
  JSFunction onStatus,
  JSFunction onMarkerClick,
);

@JS('campusMapsBridge.mountMap')
external void _jsMountMap(web.HTMLElement container);

@JS('campusMapsBridge.focusBuilding')
external void _jsFocusBuilding(String buildingId, bool viaDesignForE);

@JS('campusMapsBridge.resetCenter')
external void _jsResetCenter();

/// Web implementation connecting Flutter Web to `web/google_maps_bridge.js`.
class CampusMapService {
  static int _viewCounter = 0;

  CampusMapStatus get status => parseCampusMapStatus(_jsGetStatus());

  bool get isConfigured => _jsIsConfigured();

  void registerCallbacks({
    required void Function(CampusMapStatus status, String message) onStatus,
    required void Function(String buildingId) onMarkerClick,
  }) {
    _jsRegisterCallbacks(
      ((JSString status, JSString message) {
        onStatus(parseCampusMapStatus(status.toDart), message.toDart);
      }).toJS,
      ((JSString buildingId) {
        onMarkerClick(buildingId.toDart);
      }).toJS,
    );
  }

  void focusBuilding(String buildingId, {bool viaDesignForE = false}) {
    _jsFocusBuilding(buildingId, viaDesignForE);
  }

  void resetCenter() {
    _jsResetCenter();
  }

  Widget buildMapView() {
    _viewCounter++;
    final viewType = 'mitaoe-google-map-$_viewCounter';

    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final div = web.document.createElement('div') as web.HTMLDivElement;
      div.id = 'campus-map-container-$viewId';
      div.style.width = '100%';
      div.style.height = '100%';
      div.style.borderRadius = '14px';
      // Mount after DOM insertion on next microtask so Google Maps gets layout dimensions.
      Future<void>.microtask(() => _jsMountMap(div));
      return div;
    });

    return HtmlElementView(viewType: viewType);
  }
}
