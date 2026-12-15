import 'package:material_ui/material_ui.dart';

import '../models/location_model.dart';
import '../services/location_service.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';
import '../widgets/search_bar.dart';

/// Landing page featuring branding, hero search bar, quick navigation,
/// campus statistics from the dataset, and featured buildings.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.locationService,
    required this.onNavigateTab,
    required this.onSearchSubmitted,
    required this.onOpenLocation,
    required this.onOpenOnMap,
  });

  final LocationService locationService;
  final ValueChanged<CampusTab> onNavigateTab;
  final ValueChanged<String> onSearchSubmitted;
  final ValueChanged<LocationModel> onOpenLocation;
  final ValueChanged<LocationModel> onOpenOnMap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final service = widget.locationService;

    final quickMatches = _query.trim().isEmpty
        ? const <LocationModel>[]
        : service.searchLocations(query: _query).take(6).toList();

    return SingleChildScrollView(
      child: Column(
        children: [
          // Hero Section
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0B1F4D), Color(0xFF1F4FD8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: width < 640 ? 40 : 60,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Text(
                        'MIT ACADEMY OF ENGINEERING, ALANDI',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Find Classrooms, Laboratories & Campus Wings in Seconds',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: width < 640 ? 26 : 36,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'A fast, offline-ready campus directory with verified Google Maps building pins and browser-based QR code identification for students, faculty, and visitors.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    CampusSearchBar(
                      controller: _searchController,
                      showActionButton: true,
                      actionLabel: 'Explore',
                      onChanged: (val) => setState(() => _query = val),
                      onSubmitted: (val) => widget.onSearchSubmitted(val),
                    ),
                    if (quickMatches.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            for (int i = 0; i < quickMatches.length; i++) ...[
                              ListTile(
                                leading: Icon(
                                  quickMatches[i].isBuilding
                                      ? Icons.domain
                                      : Icons.meeting_room_outlined,
                                  color: theme.colorScheme.primary,
                                ),
                                title: Text(
                                  quickMatches[i].name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  quickMatches[i].isBuilding
                                      ? quickMatches[i].category
                                      : '${quickMatches[i].building} • ${quickMatches[i].floor}',
                                ),
                                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                                onTap: () => widget.onOpenLocation(quickMatches[i]),
                              ),
                              if (i < quickMatches.length - 1)
                                const Divider(height: 1),
                            ],
                          ],
                        ),
                      ),
                    ] else if (_query.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'No instant matches for "$_query". Press Explore to search with filters.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        _QuickPill(
                          icon: Icons.apartment_outlined,
                          label: 'Browse All ${service.allLocations.length} Locations',
                          onTap: () => widget.onNavigateTab(CampusTab.locations),
                        ),
                        _QuickPill(
                          icon: Icons.map_outlined,
                          label: 'Open Campus Map',
                          onTap: () => widget.onNavigateTab(CampusTab.map),
                        ),
                        _QuickPill(
                          icon: Icons.qr_code_scanner_outlined,
                          label: 'Scan Location QR',
                          onTap: () => widget.onNavigateTab(CampusTab.scanner),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Main body
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quick Navigation Cards
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 900
                            ? 3
                            : (constraints.maxWidth >= 600 ? 2 : 1);
                        final cardWidth =
                            (constraints.maxWidth - (cols - 1) * 16) / cols;
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: cardWidth,
                              child: _FeatureNavCard(
                                icon: Icons.search_rounded,
                                title: 'Explore Directory',
                                description:
                                    'Filter ${service.rooms.length} classrooms, labs, tutorial rooms, and workshops by building or category. Works offline after load.',
                                buttonLabel: 'Open Directory',
                                onTap: () =>
                                    widget.onNavigateTab(CampusTab.locations),
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: _FeatureNavCard(
                                icon: Icons.location_on_outlined,
                                title: 'Interactive Campus Map',
                                description:
                                    'View verified Google Maps pins for A Wing, D Wing, H Wing, and Design Building, including E Building entrance rules.',
                                buttonLabel: 'View Campus Map',
                                onTap: () => widget.onNavigateTab(CampusTab.map),
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: _FeatureNavCard(
                                icon: Icons.qr_code_scanner,
                                title: 'QR Code Scanner',
                                description:
                                    'Scan campus QR codes right in Chrome using your camera, or look up any QR ID manually to inspect room details.',
                                buttonLabel: 'Launch Scanner',
                                onTap: () =>
                                    widget.onNavigateTab(CampusTab.scanner),
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 36),

                    // Verified Dataset Overview Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF131C31)
                            : const Color(0xFFEAF0FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF263554)
                              : const Color(0xFFC7D7FE),
                        ),
                      ),
                      child: Wrap(
                        spacing: 28,
                        runSpacing: 16,
                        alignment: WrapAlignment.spaceAround,
                        children: [
                          _StatItem(
                            value: '${service.buildings.length}',
                            label: 'Campus Buildings',
                          ),
                          _StatItem(
                            value: '${service.rooms.length}',
                            label: 'Verified Rooms & Labs',
                          ),
                          _StatItem(
                            value: '${service.allLocations.length}',
                            label: 'Total Directory Records',
                          ),
                          const _StatItem(
                            value: '4',
                            label: 'Verified GPS Markers',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Featured Campus Buildings
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Campus Buildings',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Note: E Building is accessed through Design Building only. B Wing & F Wing rooms are searchable in the directory without map markers.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 960
                            ? 3
                            : (constraints.maxWidth >= 600 ? 2 : 1);
                        final itemWidth =
                            (constraints.maxWidth - (cols - 1) * 16) / cols;
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: service.buildings.map((bld) {
                            final roomCount =
                                service.roomsForBuilding(bld.building).length;
                            return SizedBox(
                              width: itemWidth,
                              child: _BuildingShowcaseCard(
                                building: bld,
                                roomCount: roomCount,
                                onOpenDetails: () => widget.onOpenLocation(bld),
                                onViewMap: () => widget.onOpenOnMap(bld),
                              ),
                            );
                          }).toList(),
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
}

class _QuickPill extends StatelessWidget {
  const _QuickPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
        backgroundColor: Colors.white.withValues(alpha: 0.1),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

class _FeatureNavCard extends StatelessWidget {
  const _FeatureNavCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? const Color(0xFF283548) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: theme.colorScheme.primary, size: 26),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.tonalIcon(
              onPressed: onTap,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _BuildingShowcaseCard extends StatelessWidget {
  const _BuildingShowcaseCard({
    required this.building,
    required this.roomCount,
    required this.onOpenDetails,
    required this.onViewMap,
  });

  final LocationModel building;
  final int roomCount;
  final VoidCallback onOpenDetails;
  final VoidCallback onViewMap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? const Color(0xFF283548) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF0B1F4D),
                  foregroundColor: Colors.white,
                  child: Text(
                    building.name.substring(0, 1),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        building.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        roomCount > 0
                            ? '$roomCount listed rooms/labs'
                            : 'Campus entrance & School of Design',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              building.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 12),
            if (building.requiresDesignEntrance)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFD97706).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Entrance: Via Design Building only',
                  style: TextStyle(
                    color: Color(0xFFB45309),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              )
            else if (building.hasDirectCoordinates)
              Text(
                'GPS: ${building.latitude!.toStringAsFixed(6)}, ${building.longitude!.toStringAsFixed(6)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF16A34A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onOpenDetails,
                    child: const Text('Details'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onViewMap,
                    icon: const Icon(Icons.map_outlined, size: 16),
                    label: Text(
                      building.requiresDesignEntrance ? 'Entrance' : 'Map',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
