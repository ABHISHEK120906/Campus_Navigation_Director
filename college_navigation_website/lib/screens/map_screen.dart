import 'package:material_ui/material_ui.dart';

import '../models/location_model.dart';
import '../services/location_service.dart';
import '../services/map_service.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

/// Interactive Google Maps screen showing ONLY the 4 verified building markers,
/// highlighting the E Building entrance rule through Design Building, and clearly
/// listing B Wing & F Wing as lacking verified coordinates.
class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.locationService,
    this.initialFocusLocation,
    required this.onOpenLocationDetails,
    required this.onBrowseWingRooms,
    required this.onNavigateTab,
  });

  final LocationService locationService;
  final LocationModel? initialFocusLocation;
  final ValueChanged<LocationModel> onOpenLocationDetails;
  final ValueChanged<String> onBrowseWingRooms;
  final ValueChanged<CampusTab> onNavigateTab;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final CampusMapService _mapService = CampusMapService();
  late final Widget _mapWidget;

  CampusMapStatus _mapStatus = CampusMapStatus.idle;
  String _statusMessage = '';
  LocationModel? _selectedLocation;
  bool _showingEBuildingEntrance = false;

  @override
  void initState() {
    super.initState();
    _mapStatus = _mapService.status;
    _mapService.registerCallbacks(
      onStatus: (status, message) {
        if (!mounted) return;
        setState(() {
          _mapStatus = status;
          _statusMessage = message;
        });
      },
      onMarkerClick: (buildingId) {
        if (!mounted) return;
        final bld = widget.locationService.findById(buildingId);
        if (bld != null) {
          setState(() {
            _selectedLocation = bld;
            _showingEBuildingEntrance = false;
          });
        }
      },
    );
    _mapWidget = _mapService.buildMapView();
    _applyInitialFocus(widget.initialFocusLocation);
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFocusLocation?.id != oldWidget.initialFocusLocation?.id) {
      _applyInitialFocus(widget.initialFocusLocation);
    }
  }

  void _applyInitialFocus(LocationModel? loc) {
    if (loc == null) return;
    final resolution = widget.locationService.resolveMapTarget(loc);
    setState(() {
      _selectedLocation = loc;
      _showingEBuildingEntrance = resolution.viaDesignBuilding;
    });
    if (resolution.hasVerifiedCoordinates && resolution.targetBuildingId != null) {
      _mapService.focusBuilding(
        resolution.targetBuildingId!,
        viaDesignForE: resolution.viaDesignBuilding,
      );
    }
  }

  void _focusBuilding(LocationModel bld) {
    final resolution = widget.locationService.resolveMapTarget(bld);
    setState(() {
      _selectedLocation = bld;
      _showingEBuildingEntrance = resolution.viaDesignBuilding;
    });
    if (resolution.hasVerifiedCoordinates && resolution.targetBuildingId != null) {
      _mapService.focusBuilding(
        resolution.targetBuildingId!,
        viaDesignForE: resolution.viaDesignBuilding,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final service = widget.locationService;
    final verifiedBuildings =
        service.buildings.where((b) => b.hasDirectCoordinates).toList();
    final eBuilding = service.findById('bld_e_building');
    final selectedResolution = _selectedLocation != null
        ? service.resolveMapTarget(_selectedLocation!)
        : null;

    final mapPanel = _buildMapCanvas(theme, isDark);
    final sidePanel = _buildSidebar(
      theme: theme,
      isDark: isDark,
      verifiedBuildings: verifiedBuildings,
      eBuilding: eBuilding,
      selectedResolution: selectedResolution,
    );

    return SingleChildScrollView(
      child: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Interactive Campus Map',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Verified GPS pins for A Wing, D Wing, H Wing, and Design Building (sole entrance to E Building).',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedLocation = null;
                              _showingEBuildingEntrance = false;
                            });
                            _mapService.resetCenter();
                          },
                          icon: const Icon(Icons.center_focus_strong),
                          label: const Text('Center on Campus'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 960) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 390, child: sidePanel),
                              const SizedBox(width: 20),
                              Expanded(
                                child: SizedBox(height: 640, child: mapPanel),
                              ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            SizedBox(height: 420, child: mapPanel),
                            const SizedBox(height: 20),
                            sidePanel,
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          AppFooter(onSelectTab: widget.onNavigateTab),
        ],
      ),
    );
  }

  Widget _buildMapCanvas(ThemeData theme, bool isDark) {
    final showFallbackOverlay = _mapStatus == CampusMapStatus.unconfigured ||
        _mapStatus == CampusMapStatus.authError ||
        _mapStatus == CampusMapStatus.loadError;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF283548) : const Color(0xFFDCE3F0),
        ),
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(child: _mapWidget),
          if (_mapStatus == CampusMapStatus.loading)
            Positioned(
              top: 12,
              left: 12,
              child: Chip(
                avatar: const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                label: const Text('Loading Google Maps...'),
              ),
            ),
          if (showFallbackOverlay)
            Positioned.fill(
              child: Container(
                color: (isDark ? const Color(0xFF0F172A) : Colors.white)
                    .withValues(alpha: 0.96),
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _mapStatus == CampusMapStatus.unconfigured
                                ? Icons.vpn_key_outlined
                                : Icons.cloud_off_outlined,
                            size: 48,
                            color: const Color(0xFFD97706),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _mapStatus == CampusMapStatus.unconfigured
                                ? 'Google Maps API Key Required'
                                : 'Google Maps Unavailable',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _statusMessage.isNotEmpty
                                ? _statusMessage
                                : 'Configure web/maps_config.js with a valid Google Maps JavaScript API key and enable Maps JavaScript API.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.08,
                              ),
                            ),
                            child: const Text(
                              'Verified Campus Coordinates:\n'
                              '• D Wing: 18.675210, 73.892604\n'
                              '• A Wing: 18.675001, 73.892382\n'
                              '• Design Building (E Building entrance): 18.674662, 73.891744\n'
                              '• H Wing: 18.675624, 73.892328',
                              style: TextStyle(fontSize: 12.5, height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSidebar({
    required ThemeData theme,
    required bool isDark,
    required List<LocationModel> verifiedBuildings,
    required LocationModel? eBuilding,
    required MapTargetResolution? selectedResolution,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Selected location / entrance card
        if (_selectedLocation != null && selectedResolution != null) ...[
          Card(
            elevation: 0,
            color: _showingEBuildingEntrance
                ? const Color(0xFFD97706).withValues(alpha: 0.12)
                : theme.colorScheme.primary.withValues(alpha: 0.08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: _showingEBuildingEntrance
                    ? const Color(0xFFD97706)
                    : theme.colorScheme.primary,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedLocation!.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    selectedResolution.entranceInstruction,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                  ),
                  if (selectedResolution.hasVerifiedCoordinates) ...[
                    const SizedBox(height: 6),
                    Text(
                      'GPS: ${selectedResolution.latitude!.toStringAsFixed(6)}, ${selectedResolution.longitude!.toStringAsFixed(6)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  FilledButton.tonal(
                    onPressed: () =>
                        widget.onOpenLocationDetails(_selectedLocation!),
                    child: const Text('Open Full Details'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        Text(
          'Verified Building Markers (4)',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        ...verifiedBuildings.map((bld) {
          final isSelected = _selectedLocation?.id == bld.id ||
              (_showingEBuildingEntrance && bld.id == 'bld_design');
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : (isDark
                          ? const Color(0xFF283548)
                          : const Color(0xFFE2E8F0)),
                  width: isSelected ? 1.8 : 1,
                ),
              ),
              child: ListTile(
                onTap: () => _focusBuilding(bld),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF0B1F4D),
                  foregroundColor: Colors.white,
                  child: Icon(Icons.location_on, size: 20),
                ),
                title: Text(
                  bld.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${bld.latitude!.toStringAsFixed(6)}, ${bld.longitude!.toStringAsFixed(6)}',
                ),
                trailing: IconButton(
                  tooltip: 'Open details',
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => widget.onOpenLocationDetails(bld),
                ),
              ),
            ),
          );
        }),

        // E Building entrance rule card
        if (eBuilding != null) ...[
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFD97706)),
            ),
            child: ListTile(
              onTap: () => _focusBuilding(eBuilding),
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFD97706),
                foregroundColor: Colors.white,
                child: Icon(Icons.sensor_door_outlined, size: 20),
              ),
              title: Text(
                eBuilding.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Entrance via Design Building only (tap to highlight Design Building entrance)',
              ),
              trailing: IconButton(
                tooltip: 'Open details',
                icon: const Icon(Icons.info_outline),
                onPressed: () => widget.onOpenLocationDetails(eBuilding),
              ),
            ),
          ),
        ],

        // Unmapped buildings notice
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF131C31) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF283548) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_off_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Wings Without Verified GPS',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'B Wing and F Wing do not have verified GPS coordinates, so no map markers are shown for them. You can still browse all their rooms in the directory.',
                style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => widget.onBrowseWingRooms('B Wing'),
                    child: const Text('B Wing Rooms (7)'),
                  ),
                  OutlinedButton(
                    onPressed: () => widget.onBrowseWingRooms('F Wing'),
                    child: const Text('F Wing Rooms (11)'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
