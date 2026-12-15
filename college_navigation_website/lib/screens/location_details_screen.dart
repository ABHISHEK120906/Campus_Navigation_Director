import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/location_model.dart';
import '../services/location_service.dart';
import '../widgets/location_card.dart';

/// Displays complete metadata, verified GPS coordinates, entrance rules,
/// QR code ID, and map action for a selected location.
class LocationDetailsScreen extends StatelessWidget {
  const LocationDetailsScreen({
    super.key,
    required this.location,
    required this.locationService,
    required this.onBack,
    required this.onViewOnMap,
    required this.onSelectRelatedLocation,
  });

  final LocationModel location;
  final LocationService locationService;
  final VoidCallback onBack;
  final ValueChanged<LocationModel> onViewOnMap;
  final ValueChanged<LocationModel> onSelectRelatedLocation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mapTarget = locationService.resolveMapTarget(location);
    final buildingRooms = location.isBuilding
        ? locationService.roomsForBuilding(location.building)
        : const <LocationModel>[];

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back'),
                ),
                const SizedBox(height: 12),

                // Main Details Card
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF283548)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                location.category,
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            if (location.room != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5A623).withValues(
                                    alpha: 0.16,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Room ${location.room}',
                                  style: const TextStyle(
                                    color: Color(0xFFB45309),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          location.name,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          location.description,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Metadata Grid
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cols = constraints.maxWidth >= 680 ? 2 : 1;
                            final cellWidth =
                                (constraints.maxWidth - (cols - 1) * 14) / cols;
                            return Wrap(
                              spacing: 14,
                              runSpacing: 14,
                              children: [
                                SizedBox(
                                  width: cellWidth,
                                  child: _InfoTile(
                                    icon: Icons.domain_outlined,
                                    label: 'Building Name',
                                    value: location.building,
                                  ),
                                ),
                                SizedBox(
                                  width: cellWidth,
                                  child: _InfoTile(
                                    icon: Icons.layers_outlined,
                                    label: 'Floor',
                                    value: location.floor.isNotEmpty
                                        ? location.floor
                                        : 'Not specified',
                                  ),
                                ),
                                SizedBox(
                                  width: cellWidth,
                                  child: _InfoTile(
                                    icon: Icons.meeting_room_outlined,
                                    label: 'Room Number',
                                    value: location.room ?? 'Building Entry',
                                  ),
                                ),
                                SizedBox(
                                  width: cellWidth,
                                  child: _InfoTile(
                                    icon: Icons.qr_code_2,
                                    label: 'QR Code ID',
                                    value: location.qrCodeId,
                                    trailing: IconButton(
                                      tooltip: 'Copy QR Code ID',
                                      icon: const Icon(Icons.copy, size: 18),
                                      onPressed: () {
                                        Clipboard.setData(
                                          ClipboardData(
                                            text: location.qrCodeId,
                                          ),
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Copied ${location.qrCodeId}',
                                            ),
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: constraints.maxWidth,
                                  child: _InfoTile(
                                    icon: Icons.gps_fixed,
                                    label: 'Verified GPS Location',
                                    value: mapTarget.hasVerifiedCoordinates
                                        ? '${mapTarget.latitude!.toStringAsFixed(6)}, ${mapTarget.longitude!.toStringAsFixed(6)} (${mapTarget.targetBuildingName})'
                                        : 'Not available — ${location.building} has no verified GPS coordinates',
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // Entrance Instructions Box
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: mapTarget.viaDesignBuilding
                                ? const Color(0xFFD97706).withValues(alpha: 0.14)
                                : mapTarget.hasVerifiedCoordinates
                                    ? const Color(0xFF16A34A).withValues(
                                        alpha: 0.1,
                                      )
                                    : const Color(0xFF64748B).withValues(
                                        alpha: 0.12,
                                      ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: mapTarget.viaDesignBuilding
                                  ? const Color(0xFFD97706)
                                  : mapTarget.hasVerifiedCoordinates
                                      ? const Color(0xFF16A34A)
                                      : const Color(0xFF64748B),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                mapTarget.viaDesignBuilding
                                    ? Icons.warning_amber_rounded
                                    : mapTarget.hasVerifiedCoordinates
                                        ? Icons.directions_walk
                                        : Icons.info_outline,
                                color: mapTarget.viaDesignBuilding
                                    ? const Color(0xFFB45309)
                                    : mapTarget.hasVerifiedCoordinates
                                        ? const Color(0xFF15803D)
                                        : const Color(0xFF475569),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      mapTarget.viaDesignBuilding
                                          ? 'Entrance Rule: Access Through Design Building Only'
                                          : 'Entrance & Location Guidance',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      mapTarget.entranceInstruction,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(height: 1.45),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Action Buttons
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            if (mapTarget.hasVerifiedCoordinates)
                              FilledButton.icon(
                                onPressed: () => onViewOnMap(location),
                                icon: const Icon(Icons.map_outlined),
                                label: Text(
                                  mapTarget.viaDesignBuilding
                                      ? 'View Design Building Entrance on Map'
                                      : 'View on Campus Map',
                                ),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            OutlinedButton.icon(
                              onPressed: onBack,
                              icon: const Icon(Icons.list_alt_outlined),
                              label: const Text('Browse Directory'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // If viewing a building, also show rooms inside this building
                if (buildingRooms.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  Text(
                    'Rooms & Facilities in ${location.building} (${buildingRooms.length})',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 900
                          ? 3
                          : (constraints.maxWidth >= 600 ? 2 : 1);
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: buildingRooms.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 190,
                        ),
                        itemBuilder: (context, index) {
                          final room = buildingRooms[index];
                          return LocationCard(
                            location: room,
                            onTap: () => onSelectRelatedLocation(room),
                          );
                        },
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
