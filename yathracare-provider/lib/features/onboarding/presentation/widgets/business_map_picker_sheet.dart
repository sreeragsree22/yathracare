import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

/// Result returned from the interactive Business Map Picker.
class BusinessLocationResult {
  final double latitude;
  final double longitude;
  final String? formattedAddress;
  final String? landmark;

  const BusinessLocationResult({
    required this.latitude,
    required this.longitude,
    this.formattedAddress,
    this.landmark,
  });
}

/// Helper function to display the interactive Business Map Picker sheet/modal.
Future<BusinessLocationResult?> showBusinessMapPicker({
  required BuildContext context,
  double? initialLatitude,
  double? initialLongitude,
  String? initialAddress,
}) {
  return showModalBottomSheet<BusinessLocationResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => BusinessMapPickerSheet(
      initialLatitude: initialLatitude,
      initialLongitude: initialLongitude,
      initialAddress: initialAddress,
    ),
  );
}

/// Reusable interactive map-based location picker modal.
/// Allows providers to search places, drag/tap to drop a business pin,
/// reverse-geocode coordinates, and confirm selection.
class BusinessMapPickerSheet extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialAddress;

  const BusinessMapPickerSheet({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.initialAddress,
  });

  @override
  State<BusinessMapPickerSheet> createState() => _BusinessMapPickerSheetState();
}

class _BusinessMapPickerSheetState extends State<BusinessMapPickerSheet> {
  // Default fallback center: Kochi, Kerala (hub center for YathraCare)
  static const LatLng _defaultCenter = LatLng(9.9312, 76.2673);

  final Geocoding _geocoding = Geocoding();
  late final MapController _mapController;
  late final TextEditingController _searchController;
  late LatLng _selectedPoint;
  String? _resolvedAddress;
  bool _isGeocoding = false;
  bool _isLocating = false;
  bool _isSearching = false;
  bool _mapError = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _searchController =
        TextEditingController(text: widget.initialAddress ?? '');

    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _selectedPoint =
          LatLng(widget.initialLatitude!, widget.initialLongitude!);
    } else {
      _selectedPoint = _defaultCenter;
    }

    _resolvedAddress = widget.initialAddress;

    // If initial coordinates exist but address is missing, resolve address
    if (widget.initialLatitude != null &&
        (widget.initialAddress == null || widget.initialAddress!.isEmpty)) {
      _reverseGeocode(_selectedPoint);
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reverseGeocode(LatLng point) async {
    setState(() => _isGeocoding = true);
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      if (placemarks.isNotEmpty && mounted) {
        final p = placemarks.first;
        final parts = <String>[
          if (p.name != null && p.name!.isNotEmpty && p.name != p.street)
            p.name!,
          if (p.street != null && p.street!.isNotEmpty) p.street!,
          if (p.subLocality != null && p.subLocality!.isNotEmpty)
            p.subLocality!,
          if (p.locality != null && p.locality!.isNotEmpty) p.locality!,
          if (p.administrativeArea != null && p.administrativeArea!.isNotEmpty)
            p.administrativeArea!,
          if (p.postalCode != null && p.postalCode!.isNotEmpty) p.postalCode!,
        ];
        final fullAddr = parts.toSet().join(', ');
        setState(() {
          _resolvedAddress =
              fullAddr.isNotEmpty ? fullAddr : 'Selected Business Location';
          _isGeocoding = false;
        });
        return;
      }
    } catch (_) {
      // Graceful offline fallback
    }
    if (mounted) {
      setState(() {
        _resolvedAddress =
            'Lat: ${_selectedPoint.latitude.toStringAsFixed(5)}, Lng: ${_selectedPoint.longitude.toStringAsFixed(5)}';
        _isGeocoding = false;
      });
    }
  }

  Future<void> _searchAddress() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isSearching = true);
    FocusScope.of(context).unfocus();

    try {
      final locations = await _geocoding.locationFromAddress(query);
      if (locations.isNotEmpty && mounted) {
        final loc = locations.first;
        final newPoint = LatLng(loc.latitude, loc.longitude);
        setState(() {
          _selectedPoint = newPoint;
          _isSearching = false;
        });
        _mapController.move(newPoint, 16.0);
        await _reverseGeocode(newPoint);
        return;
      }
    } catch (_) {
      // Geocoding query failed or unsupported
    }

    if (mounted) {
      setState(() => _isSearching = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Could not find location. You can tap directly on the map to place the pin.'),
          backgroundColor: AppColors.textSecondary,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  /// Request current GPS location explicitly when provider taps the GPS button.
  /// Does NOT silently set or overwrite business location without confirmation.
  Future<void> _useCurrentLocation() async {
    setState(() => _isLocating = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() => _isLocating = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Device location (GPS) is disabled. You can manually pan the map or search to place the pin.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            setState(() => _isLocating = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Location permission denied. You can manually pan or tap on the map to place your pin.'),
                backgroundColor: AppColors.error,
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() => _isLocating = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Location permission permanently denied. Manual map selection remains available.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );

      if (mounted) {
        final userPoint = LatLng(position.latitude, position.longitude);
        setState(() {
          _selectedPoint = userPoint;
          _isLocating = false;
        });
        _mapController.move(userPoint, 16.5);
        await _reverseGeocode(userPoint);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLocating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Unable to retrieve current GPS location. Manual map selection remains available.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _onMapTap(TapPosition tapPosition, LatLng point) {
    setState(() => _selectedPoint = point);
    _reverseGeocode(point);
  }

  void _confirmSelection() {
    Navigator.of(context).pop(
      BusinessLocationResult(
        latitude: _selectedPoint.latitude,
        longitude: _selectedPoint.longitude,
        formattedAddress: _resolvedAddress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final sheetHeight = media.size.height * 0.88;

    return Container(
      height: sheetHeight,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              // 1. Interactive Map Canvas
              Positioned.fill(
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedPoint,
                    initialZoom: 15.0,
                    onTap: _onMapTap,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.yathracare.provider',
                      errorTileCallback: (tile, error, stackTrace) {
                        if (!_mapError && mounted) {
                          setState(() => _mapError = true);
                        }
                      },
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _selectedPoint,
                          width: 48,
                          height: 48,
                          alignment: Alignment.topCenter,
                          child: const _CustomMapPinMarker(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. Top Header and Address Search Bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding:
                      EdgeInsets.fromLTRB(16, media.padding.top + 8, 16, 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(245),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(15),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Drag Handle & Header Row
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.location_on_outlined,
                                size: 20, color: AppColors.primary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Select Business Location',
                                  style: AppTextStyles.headingSmall(
                                          color: AppColors.textPrimary)
                                      .copyWith(fontSize: 14),
                                ),
                                Text(
                                  'Tap map or search to place business pin',
                                  style: AppTextStyles.caption(
                                          color: AppColors.textSecondary)
                                      .copyWith(fontSize: 10.5),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close,
                                size: 22, color: AppColors.textSecondary),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Search input
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(color: AppColors.inputBorder),
                              ),
                              child: TextField(
                                controller: _searchController,
                                style: AppTextStyles.bodyMedium(
                                        color: AppColors.textPrimary)
                                    .copyWith(fontSize: 12),
                                textInputAction: TextInputAction.search,
                                onSubmitted: (_) => _searchAddress(),
                                decoration: InputDecoration(
                                  hintText: 'Search landmark, area, or city...',
                                  hintStyle: AppTextStyles.inputHint(
                                          color: AppColors.textHint)
                                      .copyWith(fontSize: 11.5),
                                  prefixIcon: const Icon(Icons.search,
                                      size: 18, color: AppColors.textSecondary),
                                  suffixIcon: _searchController.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.clear,
                                              size: 16,
                                              color: AppColors.textSecondary),
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {});
                                          },
                                        )
                                      : null,
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 42,
                            child: ElevatedButton(
                              onPressed: _isSearching ? null : _searchAddress,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: _isSearching
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text('Search',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Map Warning Overlay if offline
              if (_mapError)
                Positioned(
                  top: media.padding.top + 105,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade400),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.wifi_off_rounded,
                            size: 16, color: Colors.amber.shade800),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Map tiles offline. You can still tap and position your business pin accurately.',
                            style: TextStyle(
                                fontSize: 10.5, color: Colors.amber.shade900),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // 4. GPS Locate Me Button & Zoom Controls
              Positioned(
                right: 16,
                bottom: 185,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'map_zoom_in',
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.textPrimary,
                      elevation: 2,
                      onPressed: () {
                        final currentZoom = _mapController.camera.zoom;
                        _mapController.move(_selectedPoint, currentZoom + 1);
                      },
                      child: const Icon(Icons.add, size: 18),
                    ),
                    const SizedBox(height: 6),
                    FloatingActionButton.small(
                      heroTag: 'map_zoom_out',
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.textPrimary,
                      elevation: 2,
                      onPressed: () {
                        final currentZoom = _mapController.camera.zoom;
                        _mapController.move(_selectedPoint, currentZoom - 1);
                      },
                      child: const Icon(Icons.remove, size: 18),
                    ),
                    const SizedBox(height: 10),
                    FloatingActionButton(
                      heroTag: 'locate_me_btn',
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      elevation: 3,
                      onPressed: _isLocating ? null : _useCurrentLocation,
                      tooltip: 'Locate device GPS',
                      child: _isLocating
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: AppColors.primary),
                            )
                          : const Icon(Icons.my_location, size: 22),
                    ),
                  ],
                ),
              ),

              // 5. Selected Location Card & Confirmation Bar
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                      16, 14, 16, media.padding.bottom + 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(18)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(25),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Coordinates & Reverse Geocoded Address Preview
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.place,
                                size: 18, color: AppColors.primary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withAlpha(20),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'Lat: ${_selectedPoint.latitude.toStringAsFixed(5)}, Lng: ${_selectedPoint.longitude.toStringAsFixed(5)}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    if (_isGeocoding) ...[
                                      const SizedBox(width: 8),
                                      const SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 1.5,
                                            color: AppColors.primary),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _resolvedAddress?.isNotEmpty == true
                                      ? _resolvedAddress!
                                      : 'Tap on the map or drag to set business location',
                                  style: AppTextStyles.bodyMedium(
                                          color: AppColors.textPrimary)
                                      .copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Confirmation & Action Buttons
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textSecondary,
                                side: const BorderSide(
                                    color: AppColors.inputBorder),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: const Text('Cancel',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w600)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 3,
                            child: ElevatedButton(
                              onPressed: _confirmSelection,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 1,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: const Text('Confirm Location',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom animated Map Pin marker widget.
class _CustomMapPinMarker extends StatelessWidget {
  const _CustomMapPinMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(60),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(
            Icons.storefront_rounded,
            size: 18,
            color: Colors.white,
          ),
        ),
        Container(
          width: 3,
          height: 8,
          color: AppColors.primary,
        ),
        Container(
          width: 8,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(40),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}

/// Reusable card widget to be embedded into any Business Location Form.
/// Displays whether location coordinates are confirmed, allows changing the pin,
/// or opening the interactive map picker.
class BusinessLocationMapCard extends StatelessWidget {
  final double? latitude;
  final double? longitude;
  final String? address;
  final VoidCallback onPickLocation;
  final VoidCallback? onClearLocation;
  final bool isRequired;

  const BusinessLocationMapCard({
    super.key,
    this.latitude,
    this.longitude,
    this.address,
    required this.onPickLocation,
    this.onClearLocation,
    this.isRequired = false,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  @override
  Widget build(BuildContext context) {
    if (!hasCoordinates) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 350;

          return Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.inputBorder,
                style: BorderStyle.solid,
              ),
            ),
            child: isNarrow
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.map_outlined,
                                size: 20, color: AppColors.primary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    text: 'Map Business Pin',
                                    style: AppTextStyles.bodyMedium(
                                            color: AppColors.textPrimary)
                                        .copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    children: [
                                      if (isRequired)
                                        const TextSpan(
                                          text: ' *',
                                          style: TextStyle(
                                            color: AppColors.error,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  'Pick exact GPS location on interactive map',
                                  style: AppTextStyles.caption(
                                          color: AppColors.textSecondary)
                                      .copyWith(fontSize: 10),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: onPickLocation,
                          icon: const Icon(Icons.add_location_alt_outlined,
                              size: 15),
                          label: const Text('Pick on Map',
                              style: TextStyle(
                                  fontSize: 11.5, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.map_outlined,
                            size: 20, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text.rich(
                              TextSpan(
                                text: 'Map Business Pin',
                                style: AppTextStyles.bodyMedium(
                                        color: AppColors.textPrimary)
                                    .copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                                children: [
                                  if (isRequired)
                                    const TextSpan(
                                      text: ' *',
                                      style: TextStyle(
                                        color: AppColors.error,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Pick exact GPS location on interactive map',
                              style: AppTextStyles.caption(
                                      color: AppColors.textSecondary)
                                  .copyWith(fontSize: 10),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: onPickLocation,
                        icon: const Icon(Icons.add_location_alt_outlined,
                            size: 14),
                        label: const Text('Pick on Map',
                            style: TextStyle(
                                fontSize: 11, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
          );
        },
      );
    }

    // When coordinates are confirmed
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF86EFAC), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E).withAlpha(25),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.check_circle_rounded,
                        size: 16, color: Color(0xFF16A34A)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Business Pin Confirmed',
                          style: AppTextStyles.bodyMedium(
                                  color: const Color(0xFF15803D))
                              .copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'GPS: ${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}',
                          style: AppTextStyles.caption(
                                  color: const Color(0xFF166534))
                              .copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton.icon(
                    onPressed: onPickLocation,
                    icon: const Icon(Icons.edit_location_alt_outlined,
                        size: 14, color: AppColors.primary),
                    label: const Text('Change',
                        style: TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold)),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  if (onClearLocation != null) ...[
                    const SizedBox(width: 2),
                    IconButton(
                      icon: const Icon(Icons.close,
                          size: 16, color: AppColors.textSecondary),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 24, minHeight: 24),
                      tooltip: 'Remove Pin',
                      onPressed: onClearLocation,
                    ),
                  ],
                ],
              ),
              if (address != null && address!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 30),
                  child: Text(
                    address!,
                    style: AppTextStyles.caption(color: AppColors.textSecondary)
                        .copyWith(fontSize: 10.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
