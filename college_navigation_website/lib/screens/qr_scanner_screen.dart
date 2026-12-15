import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../models/location_model.dart';
import '../services/location_service.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';
import '../widgets/search_bar.dart';

/// Browser-based QR code scanner using `mobile_scanner` with camera permission
/// handling, invalid QR handling, and manual QR ID / location search fallback.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({
    super.key,
    required this.locationService,
    required this.onOpenLocationDetails,
    required this.onViewOnMap,
    required this.onNavigateTab,
  });

  final LocationService locationService;
  final ValueChanged<LocationModel> onOpenLocationDetails;
  final ValueChanged<LocationModel> onViewOnMap;
  final ValueChanged<CampusTab> onNavigateTab;

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    autoStart: false,
  );
  final TextEditingController _manualController = TextEditingController();

  bool _cameraActive = false;
  bool _startingCamera = false;
  String? _cameraError;
  String? _lastScannedRaw;
  LocationModel? _matchedLocation;
  bool _unknownQrDetected = false;
  String _manualQuery = '';

  @override
  void dispose() {
    _scannerController.dispose();
    _manualController.dispose();
    super.dispose();
  }

  Future<void> _startCamera() async {
    setState(() {
      _startingCamera = true;
      _cameraError = null;
    });
    try {
      await _scannerController.start();
      if (!mounted) return;
      setState(() {
        _cameraActive = true;
        _startingCamera = false;
      });
    } on MobileScannerException catch (e) {
      if (!mounted) return;
      setState(() {
        _cameraActive = false;
        _startingCamera = false;
        _cameraError = _friendlyCameraError(e);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cameraActive = false;
        _startingCamera = false;
        _cameraError = 'Unable to access browser camera: $e';
      });
    }
  }

  Future<void> _stopCamera() async {
    await _scannerController.stop();
    if (!mounted) return;
    setState(() {
      _cameraActive = false;
      _startingCamera = false;
    });
  }

  String _friendlyCameraError(MobileScannerException e) {
    switch (e.errorCode) {
      case MobileScannerErrorCode.permissionDenied:
        return 'Camera permission was denied in Chrome. Allow camera access in your browser site settings or use the manual QR/location search below.';
      case MobileScannerErrorCode.unsupported:
        return 'Camera scanning is not supported in this browser context (HTTPS or localhost is required). Use the manual QR/location search below.';
      default:
        return e.errorDetails?.message ??
            'No camera detected or camera is currently unavailable. You can still look up any QR ID or room manually.';
    }
  }

  void _handleQrPayload(String rawValue) {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) return;

    final found = widget.locationService.findByQrCode(trimmed);
    setState(() {
      _lastScannedRaw = trimmed;
      _matchedLocation = found;
      _unknownQrDetected = found == null;
    });
  }

  void _resetScanResult() {
    setState(() {
      _lastScannedRaw = null;
      _matchedLocation = null;
      _unknownQrDetected = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final manualResults = _manualQuery.trim().isEmpty
        ? const <LocationModel>[]
        : widget.locationService.searchLocations(query: _manualQuery).take(6).toList();

    return SingleChildScrollView(
      child: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Campus QR Code Scanner',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Scan a room or building QR code using your Chrome camera, or verify a QR Code ID / room manually below.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 880;
                        final scannerCard = _buildScannerCard(theme, isDark);
                        final resultAndManual = _buildResultAndManualCard(
                          theme: theme,
                          isDark: isDark,
                          manualResults: manualResults,
                        );

                        if (isWide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 5, child: scannerCard),
                              const SizedBox(width: 20),
                              Expanded(flex: 5, child: resultAndManual),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            scannerCard,
                            const SizedBox(height: 20),
                            resultAndManual,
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

  Widget _buildScannerCard(ThemeData theme, bool isDark) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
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
                Icon(Icons.videocam_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Browser Camera Scanner',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AspectRatio(
              aspectRatio: 4 / 3,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: _cameraActive
                    ? Stack(
                        children: [
                          MobileScanner(
                            controller: _scannerController,
                            onDetect: (capture) {
                              for (final barcode in capture.barcodes) {
                                final raw = barcode.rawValue;
                                if (raw != null && raw.trim().isNotEmpty) {
                                  if (raw.trim() != _lastScannedRaw) {
                                    _handleQrPayload(raw);
                                  }
                                  break;
                                }
                              }
                            },
                            errorBuilder: (context, error) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    _friendlyCameraError(error),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              );
                            },
                          ),
                          Center(
                            child: Container(
                              width: 210,
                              height: 210,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFFF5A623),
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.qr_code_scanner,
                                size: 56,
                                color: Colors.white70,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _startingCamera
                                    ? 'Requesting Chrome camera permission...'
                                    : (_cameraError ??
                                        'Click "Enable Camera & Scan" to grant browser camera permission and scan a campus QR code.'),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _cameraError != null
                                      ? const Color(0xFFFCA5A5)
                                      : Colors.white70,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (!_cameraActive)
                  FilledButton.icon(
                    onPressed: _startingCamera ? null : _startCamera,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(
                      _startingCamera
                          ? 'Starting Camera...'
                          : 'Enable Camera & Scan',
                    ),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: _stopCamera,
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text('Stop Camera'),
                  ),
                if (_lastScannedRaw != null)
                  TextButton.icon(
                    onPressed: _resetScanResult,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Clear Result'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultAndManualCard({
    required ThemeData theme,
    required bool isDark,
    required List<LocationModel> manualResults,
  }) {
    final matched = _matchedLocation;
    final matchedResolution = matched != null
        ? widget.locationService.resolveMapTarget(matched)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (matched != null && matchedResolution != null) ...[
          Card(
            elevation: 0,
            color: const Color(0xFF16A34A).withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFF16A34A)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: Color(0xFF15803D),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Location Identified',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    matched.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${matched.building} • ${matched.floor.isNotEmpty ? matched.floor : matched.category} • QR: ${matched.qrCodeId}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(matched.description),
                  const SizedBox(height: 10),
                  if (matchedResolution.viaDesignBuilding)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD97706).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        matchedResolution.entranceInstruction,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () => widget.onOpenLocationDetails(matched),
                        icon: const Icon(Icons.info_outline),
                        label: const Text('Open Full Details'),
                      ),
                      if (matchedResolution.hasVerifiedCoordinates)
                        OutlinedButton.icon(
                          onPressed: () => widget.onViewOnMap(matched),
                          icon: const Icon(Icons.map_outlined),
                          label: const Text('View on Campus Map'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
        ] else if (_unknownQrDetected) ...[
          Card(
            elevation: 0,
            color: const Color(0xFFDC2626).withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFDC2626)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.error_outline, color: Color(0xFFDC2626)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Unknown or Invalid QR Code',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scanned value "$_lastScannedRaw" does not match any verified MITAOE location QR ID or room code.',
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _resetScanResult,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Try Another QR Code'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],

        // Manual QR lookup / search alternative
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: isDark ? const Color(0xFF283548) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Manual QR ID or Location Lookup',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'No camera or scanning offline? Enter a QR Code ID (e.g., MITAOE-RM-D-302A) or search by room name/number.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                CampusSearchBar(
                  controller: _manualController,
                  hintText: 'Enter QR ID (MITAOE-RM-D-302A) or room (D-302A)...',
                  showActionButton: true,
                  actionLabel: 'Lookup',
                  onChanged: (val) => setState(() => _manualQuery = val),
                  onSubmitted: (val) => _handleQrPayload(val),
                ),
                const SizedBox(height: 14),
                Text(
                  'Sample QR IDs to test:',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'MITAOE-RM-D-302A',
                    'MITAOE-RM-E-001',
                    'MITAOE-BLD-DESIGN',
                    'MITAOE-RM-F-004',
                    'INVALID-QR-TEST',
                  ].map((sample) {
                    return ActionChip(
                      label: Text(sample, style: const TextStyle(fontSize: 12)),
                      onPressed: () {
                        _manualController.text = sample;
                        setState(() => _manualQuery = sample);
                        _handleQrPayload(sample);
                      },
                    );
                  }).toList(),
                ),
                if (manualResults.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(),
                  ...manualResults.map(
                    (loc) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        loc.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text('${loc.building} • ${loc.qrCodeId}'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () => widget.onOpenLocationDetails(loc),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
