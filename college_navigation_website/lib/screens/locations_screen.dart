import 'package:material_ui/material_ui.dart';

import '../models/location_model.dart';
import '../services/location_service.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';
import '../widgets/location_card.dart';
import '../widgets/search_bar.dart';

/// Complete campus directory supporting instant search and filtering by
/// category and building.
class LocationsScreen extends StatefulWidget {
  const LocationsScreen({
    super.key,
    required this.locationService,
    required this.initialQuery,
    this.initialBuilding,
    required this.onOpenLocation,
    required this.onNavigateTab,
  });

  final LocationService locationService;
  final String initialQuery;
  final String? initialBuilding;
  final ValueChanged<LocationModel> onOpenLocation;
  final ValueChanged<CampusTab> onNavigateTab;

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  late final TextEditingController _searchController;
  String _query = '';
  String? _selectedCategory;
  String? _selectedBuilding;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _selectedBuilding = widget.initialBuilding;
    _searchController = TextEditingController(text: _query);
  }

  @override
  void didUpdateWidget(covariant LocationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery) {
      _query = widget.initialQuery;
      _searchController.text = _query;
    }
    if (widget.initialBuilding != oldWidget.initialBuilding) {
      _selectedBuilding = widget.initialBuilding;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _query = '';
      _selectedCategory = null;
      _selectedBuilding = null;
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = widget.locationService;
    final results = service.searchLocations(
      query: _query,
      category: _selectedCategory,
      building: _selectedBuilding,
    );

    final hasFilters =
        _query.isNotEmpty ||
        _selectedCategory != null ||
        _selectedBuilding != null;

    return SingleChildScrollView(
      child: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Explore Campus Locations',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Search instantly by room name, room number (e.g., D-302A, HBM-10), building, or category. All ${service.allLocations.length} records work offline.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Search + Building dropdown row
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 760;
                        final searchBar = CampusSearchBar(
                          controller: _searchController,
                          onChanged: (val) => setState(() => _query = val),
                          onSubmitted: (val) => setState(() => _query = val),
                        );
                        final buildingDropdown = DropdownButtonFormField<String?>(
                          initialValue: _selectedBuilding,
                          decoration: InputDecoration(
                            labelText: 'Building / Wing',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('All Buildings'),
                            ),
                            ...service.buildingNames.map(
                              (b) => DropdownMenuItem<String?>(
                                value: b,
                                child: Text(b),
                              ),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedBuilding = val),
                        );

                        if (isWide) {
                          return Row(
                            children: [
                              Expanded(flex: 3, child: searchBar),
                              const SizedBox(width: 14),
                              Expanded(flex: 1, child: buildingDropdown),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            searchBar,
                            const SizedBox(height: 12),
                            buildingDropdown,
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    // Category filter chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilterChip(
                          label: Text('All (${service.allLocations.length})'),
                          selected: _selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                        ),
                        ...service.categories.map((cat) {
                          final count = service.categoryCounts()[cat] ?? 0;
                          return FilterChip(
                            label: Text('$cat ($count)'),
                            selected: _selectedCategory == cat,
                            onSelected: (selected) => setState(
                              () => _selectedCategory = selected ? cat : null,
                            ),
                          );
                        }),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Results summary bar
                    Row(
                      children: [
                        Text(
                          'Showing ${results.length} of ${service.allLocations.length} locations',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        if (hasFilters)
                          TextButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(Icons.filter_alt_off, size: 18),
                            label: const Text('Clear Filters'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (results.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(36),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.search_off, size: 48),
                            const SizedBox(height: 12),
                            Text(
                              'No matching campus locations found',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Try searching by room ID (e.g., A-105, D-302A, E-001, F-004, H-101) or clear your active filters.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.tonal(
                              onPressed: _clearFilters,
                              child: const Text('Reset Search & Filters'),
                            ),
                          ],
                        ),
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 1020
                              ? 3
                              : (constraints.maxWidth >= 640 ? 2 : 1);
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: results.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              mainAxisExtent: 196,
                            ),
                            itemBuilder: (context, index) {
                              final loc = results[index];
                              return LocationCard(
                                location: loc,
                                onTap: () => widget.onOpenLocation(loc),
                              );
                            },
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
