import 'package:material_ui/material_ui.dart';

import 'models/location_model.dart';
import 'screens/home_screen.dart';
import 'screens/location_details_screen.dart';
import 'screens/locations_screen.dart';
import 'screens/map_screen.dart';
import 'screens/qr_scanner_screen.dart';
import 'services/location_service.dart';
import 'widgets/app_header.dart';

/// Root application widget configuring light/dark themes, campus data loading,
/// and top-level website navigation.
class CollegeNavigationApp extends StatefulWidget {
  const CollegeNavigationApp({super.key, this.locationService});

  final LocationService? locationService;

  @override
  State<CollegeNavigationApp> createState() => _CollegeNavigationAppState();
}

class _CollegeNavigationAppState extends State<CollegeNavigationApp> {
  late final LocationService _locationService;
  bool _ownsService = false;
  bool _isDarkMode = false;

  CampusTab _activeTab = CampusTab.home;
  LocationModel? _selectedLocation;
  LocationModel? _mapFocusLocation;
  String _locationsSearchQuery = '';
  String? _locationsBuildingFilter;

  @override
  void initState() {
    super.initState();
    if (widget.locationService != null) {
      _locationService = widget.locationService!;
    } else {
      _locationService = LocationService();
      _ownsService = true;
      _locationService.loadFromAssets();
    }
  }

  @override
  void dispose() {
    if (_ownsService) {
      _locationService.dispose();
    }
    super.dispose();
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    const primary = Color(0xFF1F4FD8);
    const secondary = Color(0xFFF5A623);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      primary: isDark ? const Color(0xFF60A5FA) : primary,
      secondary: secondary,
      surface: isDark ? const Color(0xFF131C31) : Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF0B1120) : const Color(0xFFF4F6FB),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF131C31) : Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  void _selectTab(CampusTab tab) {
    setState(() {
      _activeTab = tab;
      _selectedLocation = null;
      if (tab != CampusTab.locations) {
        _locationsBuildingFilter = null;
      }
    });
  }

  void _openLocationDetails(LocationModel location) {
    setState(() {
      _selectedLocation = location;
    });
  }

  void _openOnMap(LocationModel location) {
    setState(() {
      _selectedLocation = null;
      _mapFocusLocation = location;
      _activeTab = CampusTab.map;
    });
  }

  void _openLocationsWithQuery(String query) {
    setState(() {
      _selectedLocation = null;
      _locationsSearchQuery = query;
      _locationsBuildingFilter = null;
      _activeTab = CampusTab.locations;
    });
  }

  void _openLocationsForBuilding(String buildingName) {
    setState(() {
      _selectedLocation = null;
      _locationsSearchQuery = '';
      _locationsBuildingFilter = buildingName;
      _activeTab = CampusTab.locations;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MITAOE Campus Navigator',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: ListenableBuilder(
        listenable: _locationService,
        builder: (context, _) {
          return Scaffold(
            body: Column(
              children: [
                AppHeader(
                  activeTab: _activeTab,
                  onSelectTab: _selectTab,
                  isDarkMode: _isDarkMode,
                  onToggleTheme: () =>
                      setState(() => _isDarkMode = !_isDarkMode),
                ),
                Expanded(child: _buildBody()),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_locationService.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading campus directory...'),
          ],
        ),
      );
    }

    if (_locationService.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                _locationService.error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _locationService.loadFromAssets,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_selectedLocation != null) {
      return LocationDetailsScreen(
        location: _selectedLocation!,
        locationService: _locationService,
        onBack: () => setState(() => _selectedLocation = null),
        onViewOnMap: _openOnMap,
        onSelectRelatedLocation: _openLocationDetails,
      );
    }

    switch (_activeTab) {
      case CampusTab.home:
        return HomeScreen(
          locationService: _locationService,
          onNavigateTab: _selectTab,
          onSearchSubmitted: _openLocationsWithQuery,
          onOpenLocation: _openLocationDetails,
          onOpenOnMap: _openOnMap,
        );
      case CampusTab.locations:
        return LocationsScreen(
          locationService: _locationService,
          initialQuery: _locationsSearchQuery,
          initialBuilding: _locationsBuildingFilter,
          onOpenLocation: _openLocationDetails,
          onNavigateTab: _selectTab,
        );
      case CampusTab.map:
        return MapScreen(
          locationService: _locationService,
          initialFocusLocation: _mapFocusLocation,
          onOpenLocationDetails: _openLocationDetails,
          onBrowseWingRooms: _openLocationsForBuilding,
          onNavigateTab: _selectTab,
        );
      case CampusTab.scanner:
        return QrScannerScreen(
          locationService: _locationService,
          onOpenLocationDetails: _openLocationDetails,
          onViewOnMap: _openOnMap,
          onNavigateTab: _selectTab,
        );
    }
  }
}
