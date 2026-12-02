import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/features/profile/data/models/emergency_contact_model.dart';
import 'package:yathra_care/features/profile/presentation/providers/profile_providers.dart';
import 'package:yathra_care/features/sos/data/models/emergency_helpline_model.dart';
import 'package:yathra_care/features/sos/data/models/sos_trigger_response_model.dart';
import 'package:yathra_care/features/sos/providers/sos_providers.dart';
import 'package:yathra_care/features/vehicles/providers/user_vehicles_providers.dart';

class SosEmergencyScreen extends ConsumerStatefulWidget {
  const SosEmergencyScreen({super.key});

  @override
  ConsumerState<SosEmergencyScreen> createState() => _SosEmergencyScreenState();
}

class _SosEmergencyScreenState extends ConsumerState<SosEmergencyScreen> {
  @override
  void deactivate() {
    ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
    super.deactivate();
  }

  Future<void> _launchDialer(String number) async {
    final cleanNumber = number.replaceAll(RegExp(r'[^0-9+]'), '');
    final locationService = ref.read(locationServiceProvider);
    final success = await locationService.launchPhoneDialer(cleanNumber.isNotEmpty ? cleanNumber : number);
    if (!success && mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text('Unable to open phone dialer for $number.'),
          backgroundColor: AppColors.sosRed,
        ),
      );
    }
  }

  Future<void> _launchMap(UserLocationResult? location) async {
    if (location == null || !location.isSuccess) {
      final message = location?.errorMessage ?? 'GPS location is currently unavailable.';
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.sosRed,
            action: SnackBarAction(
              label: 'RETRY',
              textColor: Colors.white,
              onPressed: () {
                ref.read(sosLocationProvider.notifier).fetchLocation();
              },
            ),
          ),
        );
      }
      return;
    }

    final locationService = ref.read(locationServiceProvider);
    final success = await locationService.launchMapApp(
      location.latitude,
      location.longitude,
    );

    if (!success && mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Could not open map application.'),
          backgroundColor: AppColors.sosRed,
        ),
      );
    }
  }

  void _showEmergencyServicesDialog() {
    final cs = Theme.of(context).colorScheme;
    final helplinesAsync = ref.read(sosHelplinesProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (ctx) => Consumer(
        builder: (context, ref, _) {
          final helplinesState = ref.watch(sosHelplinesProvider);

          return Padding(
            padding: EdgeInsets.only(
              left: 20.0,
              right: 20.0,
              top: 24.0,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24.0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: AppColors.sosRed.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.sosRed,
                        size: 24.0,
                      ),
                    ),
                    const SizedBox(width: 12.0),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Emergency Helplines',
                          style: TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                        Text(
                          'Select a helpline to immediately open phone dialer',
                          style: TextStyle(
                            fontSize: 12.0,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20.0),
                helplinesState.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, __) => _buildFallbackHelplines(context),
                  data: (helplines) {
                    if (helplines.isEmpty) {
                      return _buildFallbackHelplines(context);
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: helplines.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10.0),
                      itemBuilder: (context, i) {
                        final h = helplines[i];
                        return _buildServiceDialTile(
                          context,
                          icon: h.icon.isNotEmpty ? h.icon : '??',
                          title: h.displayTitle,
                          number: h.number,
                          subtitle: h.subtitle,
                          color: h.displayColor,
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 12.0),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFallbackHelplines(BuildContext context) {
    return Column(
      children: [
        _buildServiceDialTile(
          context,
          icon: '?',
          title: 'National Emergency',
          number: '112',
          subtitle: 'All-in-One Helpline',
          color: const Color(0xFF2E7D32),
        ),
        const SizedBox(height: 10.0),
        _buildServiceDialTile(
          context,
          icon: '??',
          title: 'Police Helpline',
          number: '100',
          subtitle: 'State Police Emergency',
          color: const Color(0xFF1E88E5),
        ),
        const SizedBox(height: 10.0),
        _buildServiceDialTile(
          context,
          icon: '??',
          title: 'Ambulance Service',
          number: '108',
          subtitle: 'Medical Emergency & Rescue',
          color: AppColors.sosRed,
        ),
        const SizedBox(height: 10.0),
        _buildServiceDialTile(
          context,
          icon: '??',
          title: 'Fire Force',
          number: '101',
          subtitle: 'Fire & Disaster Rescue',
          color: const Color(0xFFE65100),
        ),
      ],
    );
  }

  Widget _buildServiceDialTile(
    BuildContext context, {
    required String icon,
    required String title,
    required String number,
    required String subtitle,
    required Color color,
  }) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        _launchDialer(number);
      },
      borderRadius: BorderRadius.circular(14.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.0),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22.0)),
            const SizedBox(width: 14.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.0,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Row(
                children: [
                  const Icon(Icons.call, size: 13.0, color: Colors.white),
                  const SizedBox(width: 4.0),
                  Text(
                    number,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Trigger SOS Alert Bottom Sheet (POST /api/user/sos/trigger)
  void _showTriggerSosModal() {
    final cs = Theme.of(context).colorScheme;
    final location = ref.read(sosLocationProvider).valueOrNull;
    final vehicles = ref.read(userVehiclesProvider);

    String selectedEmergencyType = 'breakdown';
    String? selectedVehicleId = vehicles.isNotEmpty ? vehicles.first.id : null;
    final noteCtrl = TextEditingController();
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final types = [
            {'key': 'breakdown', 'label': 'Vehicle Breakdown', 'icon': Icons.car_crash_rounded},
            {'key': 'accident', 'label': 'Accident', 'icon': Icons.warning_rounded},
            {'key': 'medical', 'label': 'Medical Emergency', 'icon': Icons.medical_services_rounded},
            {'key': 'puncture', 'label': 'Flat Tyre', 'icon': Icons.tire_repair_rounded},
            {'key': 'fuel', 'label': 'Out of Fuel', 'icon': Icons.local_gas_station_rounded},
            {'key': 'other', 'label': 'Other', 'icon': Icons.help_outline_rounded},
          ];

          return Padding(
            padding: EdgeInsets.only(
              left: 20.0,
              right: 20.0,
              top: 24.0,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24.0,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          color: AppColors.sosRed.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.emergency_rounded, color: AppColors.sosRed, size: 24.0),
                      ),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trigger Emergency SOS',
                              style: TextStyle(
                                fontSize: 18.0,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                            Text(
                              'Nearby responders & helplines will be notified',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18.0),

                  // Location status banner
                  Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: (location != null && location.isSuccess)
                          ? const Color(0xFF2E7D32).withValues(alpha: 0.1)
                          : Colors.amber.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                        color: (location != null && location.isSuccess)
                            ? const Color(0xFF2E7D32).withValues(alpha: 0.4)
                            : Colors.amber.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          (location != null && location.isSuccess)
                              ? Icons.location_on_rounded
                              : Icons.location_searching_rounded,
                          color: (location != null && location.isSuccess)
                              ? const Color(0xFF2E7D32)
                              : Colors.amber[800],
                          size: 20.0,
                        ),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Text(
                            (location != null && location.isSuccess)
                                ? location.fullAddress
                                : 'Location fetching... GPS coordinates will be attached if available.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16.0),

                  // Emergency Type selection
                  Text(
                    'Select Emergency Type',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: types.map((t) {
                      final isSelected = selectedEmergencyType == t['key'];
                      return ChoiceChip(
                        avatar: Icon(
                          t['icon'] as IconData,
                          size: 16.0,
                          color: isSelected ? Colors.white : cs.onSurface,
                        ),
                        label: Text(
                          t['label'] as String,
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : cs.onSurface,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.sosRed,
                        onSelected: (selected) {
                          if (selected) {
                            setModalState(() {
                              selectedEmergencyType = t['key'] as String;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16.0),

                  // Vehicle Selector (if vehicles exist)
                  if (vehicles.isNotEmpty) ...[
                    Text(
                      'Select Vehicle (Optional)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    DropdownButtonFormField<String?>(
                      value: selectedVehicleId,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('No Vehicle / Pedestrian'),
                        ),
                        ...vehicles.map((v) => DropdownMenuItem<String?>(
                              value: v.id,
                              child: Text('${v.displayName} (${v.registrationNumber})'),
                            )),
                      ],
                      onChanged: (val) {
                        setModalState(() {
                          selectedVehicleId = val;
                        });
                      },
                    ),
                    const SizedBox(height: 14.0),
                  ],

                  // Additional Note (Optional)
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Emergency Details / Note (Optional)',
                      hintText: 'e.g. Engine stalled on highway, need quick towing/mechanic',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                    ),
                  ),
                  const SizedBox(height: 20.0),

                  // Submit SOS Button
                  SizedBox(
                    width: double.infinity,
                    height: 50.0,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.sosRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25.0),
                        ),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              setModalState(() {
                                isSubmitting = true;
                              });

                              try {
                                final loc = ref.read(sosLocationProvider).valueOrNull;
                                final double lat = (loc != null && loc.isSuccess) ? loc.latitude : 10.10842;
                                final double lng = (loc != null && loc.isSuccess) ? loc.longitude : 76.35621;
                                final String addr = (loc != null && loc.isSuccess && loc.fullAddress.isNotEmpty)
                                    ? loc.fullAddress
                                    : 'Current Location';

                                final int? vId = selectedVehicleId != null ? int.tryParse(selectedVehicleId!) : null;

                                final res = await ref.read(sosRepositoryProvider).triggerSos(
                                      latitude: lat,
                                      longitude: lng,
                                      address: addr,
                                      emergencyType: selectedEmergencyType,
                                      vehicleId: vId,
                                      note: noteCtrl.text.trim(),
                                    );

                                if (mounted) {
                                  Navigator.pop(ctx);
                                  _showSosConfirmationModal(res);
                                }
                              } catch (e) {
                                setModalState(() {
                                  isSubmitting = false;
                                });
                                if (mounted) {
                                  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to trigger SOS: $e'),
                                      backgroundColor: AppColors.sosRed,
                                    ),
                                  );
                                }
                              }
                            },
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 20.0,
                              height: 20.0,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0),
                            )
                          : const Icon(Icons.send_rounded, size: 20.0),
                      label: Text(
                        isSubmitting ? 'TRIGGERING SOS...' : 'SEND SOS ALERT NOW',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Shows confirmation sheet after SOS is successfully recorded
  void _showSosConfirmationModal(SosTriggerResponseModel response) {
    final cs = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20.0,
          right: 20.0,
          top: 24.0,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24.0,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF2E7D32),
                    size: 48.0,
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              Center(
                child: Text(
                  'SOS Alert Recorded!',
                  style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 4.0),
              Center(
                child: Text(
                  response.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.0,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 16.0),

              // SOS Details card
              Container(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14.0),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text('ALERT ID', style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                        const SizedBox(height: 2.0),
                        Text('#${response.sosId}', style: TextStyle(fontSize: 15.0, fontWeight: FontWeight.w800, color: cs.primary)),
                      ],
                    ),
                    Container(height: 28.0, width: 1.0, color: cs.outline.withValues(alpha: 0.3)),
                    Column(
                      children: [
                        Text('STATUS', style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                        const SizedBox(height: 2.0),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6.0),
                          ),
                          child: Text(
                            response.status.toUpperCase(),
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.amber[900]),
                          ),
                        ),
                      ],
                    ),
                    Container(height: 28.0, width: 1.0, color: cs.outline.withValues(alpha: 0.3)),
                    Column(
                      children: [
                        Text('TYPE', style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                        const SizedBox(height: 2.0),
                        Text(
                          response.emergencyType.toUpperCase(),
                          style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w700, color: cs.onSurface),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20.0),

              // Nearby Responders list
              if (response.nearbyResponders.isNotEmpty) ...[
                Text(
                  'Nearby Responders Dispatched',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 8.0),
                ...response.nearbyResponders.map((r) => Container(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: cs.outline.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16.0,
                            backgroundColor: cs.primary.withValues(alpha: 0.15),
                            child: Icon(Icons.local_shipping_rounded, color: cs.primary, size: 16.0),
                          ),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.name,
                                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: cs.onSurface),
                                ),
                                Text(
                                  '${r.distanceKm} km away',
                                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          if (r.contact.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.call, color: Color(0xFF00A82D)),
                              onPressed: () => _launchDialer(r.contact),
                            ),
                        ],
                      ),
                    )),
                const SizedBox(height: 14.0),
              ],

              // Response Helplines
              if (response.helplines.isNotEmpty) ...[
                Text(
                  'Direct Helplines',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 8.0),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: response.helplines.map((h) => ActionChip(
                        avatar: const Icon(Icons.call, size: 14.0, color: Colors.white),
                        label: Text('${h.displayTitle} (${h.number})', style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                        backgroundColor: h.displayColor,
                        onPressed: () => _launchDialer(h.number),
                      )).toList(),
                ),
                const SizedBox(height: 20.0),
              ],

              // Dismiss button
              SizedBox(
                width: double.infinity,
                height: 48.0,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('GOT IT, THANK YOU', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddContactSheet() {
    final cs = Theme.of(context).colorScheme;
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final relationCtrl = TextEditingController();
    bool isPrimary = false;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20.0,
            right: 20.0,
            top: 24.0,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Emergency Contact',
                style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w700, color: cs.onSurface),
              ),
              const SizedBox(height: 6.0),
              Text(
                'Save a trusted contact to quickly reach during emergencies.',
                style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 16.0),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Contact Name *',
                  hintText: 'e.g. Mother, Brother, Doctor',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12.0),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number *',
                  hintText: '+91 98765 43210',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12.0),
              TextField(
                controller: relationCtrl,
                decoration: const InputDecoration(
                  labelText: 'Relationship (Optional)',
                  hintText: 'e.g. Family, Friend, Doctor',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8.0),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: isPrimary,
                title: Text(
                  'Set as primary emergency contact',
                  style: TextStyle(fontSize: 13.0, color: cs.onSurface),
                ),
                onChanged: (val) {
                  setSheetState(() {
                    isPrimary = val ?? false;
                  });
                },
              ),
              const SizedBox(height: 16.0),
              SizedBox(
                width: double.infinity,
                height: 48.0,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sosRed,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          final name = nameCtrl.text.trim();
                          final phone = phoneCtrl.text.trim();
                          if (name.isEmpty || phone.isEmpty) {
                            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                              const SnackBar(content: Text('Please enter both name and phone number.')),
                            );
                            return;
                          }

                          setSheetState(() {
                            isSaving = true;
                          });

                          try {
                            await ref.read(emergencyContactsProvider.notifier).addContact(
                                  name: name,
                                  phone: phone,
                                  relation: relationCtrl.text.trim(),
                                  isPrimary: isPrimary,
                                );

                            if (mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                                const SnackBar(content: Text('Emergency contact saved successfully!')),
                              );
                            }
                          } catch (e) {
                            setSheetState(() {
                              isSaving = false;
                            });
                            if (mounted) {
                              ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                                SnackBar(
                                  content: Text('Failed to save contact: $e'),
                                  backgroundColor: AppColors.sosRed,
                                ),
                              );
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20.0,
                          height: 20.0,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0),
                        )
                      : const Text('Save Contact', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDeleteContact(UserEmergencyContact contact) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Contact'),
        content: Text('Remove ${contact.name} from your emergency contacts?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await ref.read(emergencyContactsProvider.notifier).deleteContact(contact.id);
              if (mounted) {
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Emergency contact removed.' : 'Failed to remove contact.'),
                  ),
                );
              }
            },
            child: const Text('REMOVE', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locationAsync = ref.watch(sosLocationProvider);
    final emergencyContactsAsync = ref.watch(emergencyContactsProvider);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
        }
      },
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          backgroundColor: cs.surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
            onPressed: () {
              ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
              Navigator.pop(context);
            },
          ),
          title: Column(
            children: [
              Text(
                'Emergency SOS',
                style: TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2.0),
              Text(
                'Get immediate help in case of an emergency.',
                style: TextStyle(
                  fontSize: 11.0,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Emergency SOS Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.sosRed,
                        AppColors.sosRed.withValues(alpha: 0.85),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20.0),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.sosRed.withValues(alpha: 0.35),
                        blurRadius: 16.0,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.error_outline_rounded,
                              color: Colors.white,
                              size: 28.0,
                            ),
                          ),
                          const SizedBox(width: 14.0),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Emergency SOS',
                                  style: TextStyle(
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 2.0),
                                Text(
                                  'Dispatch alerts & notify emergency services immediately.',
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20.0),
                      SizedBox(
                        width: double.infinity,
                        height: 50.0,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.sosRed,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25.0),
                            ),
                          ),
                          onPressed: _showTriggerSosModal,
                          icon: const Icon(Icons.emergency_rounded, color: AppColors.sosRed, size: 24.0),
                          label: const Text(
                            'EMERGENCY SOS',
                            style: TextStyle(
                              fontSize: 15.0,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                        ),
                        onPressed: _showEmergencyServicesDialog,
                        icon: const Icon(Icons.phone_in_talk_rounded, size: 16.0, color: Colors.white70),
                        label: const Text(
                          'Quick Dial Helplines (112, 100, 108, 101)',
                          style: TextStyle(fontSize: 12.0, color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22.0),

                // 2. Emergency Contacts Section (Dynamic CRUD)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.people_alt_rounded, size: 18.0, color: cs.primary),
                        const SizedBox(width: 8.0),
                        Text(
                          'Emergency Contacts',
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: _showAddContactSheet,
                      icon: const Icon(Icons.add, size: 16.0),
                      label: const Text(
                        'Add Contact',
                        style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),

                emergencyContactsAsync.when(
                  loading: () => Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      color: AppColors.sosRed.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.sosRed),
                        const SizedBox(width: 10.0),
                        Expanded(child: Text('Failed to load contacts: $err', style: const TextStyle(fontSize: 12.0))),
                        TextButton(
                          onPressed: () => ref.read(emergencyContactsProvider.notifier).loadContacts(),
                          child: const Text('RETRY'),
                        ),
                      ],
                    ),
                  ),
                  data: (contacts) {
                    if (contacts.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(color: cs.outline.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.contact_phone_outlined, size: 36.0, color: cs.onSurfaceVariant),
                            const SizedBox(height: 8.0),
                            Text(
                              'No Emergency Contacts Added',
                              style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w700, color: cs.onSurface),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              'Add trusted contacts who can be reached immediately during emergencies.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                            ),
                            const SizedBox(height: 12.0),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cs.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
                              ),
                              onPressed: _showAddContactSheet,
                              icon: const Icon(Icons.add, size: 16.0),
                              label: const Text('Add First Contact', style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: contacts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10.0),
                      itemBuilder: (context, index) {
                        final contact = contacts[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14.0),
                            border: Border.all(
                              color: contact.isPrimary ? cs.primary.withValues(alpha: 0.5) : cs.outline.withValues(alpha: 0.3),
                              width: contact.isPrimary ? 1.2 : 0.8,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20.0,
                                backgroundColor: contact.isPrimary
                                    ? cs.primary.withValues(alpha: 0.2)
                                    : cs.onSurface.withValues(alpha: 0.08),
                                child: Icon(
                                  Icons.person,
                                  color: contact.isPrimary ? cs.primary : cs.onSurface,
                                  size: 20.0,
                                ),
                              ),
                              const SizedBox(width: 12.0),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          contact.name,
                                          style: TextStyle(
                                            fontSize: 14.0,
                                            fontWeight: FontWeight.w700,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                        if (contact.isPrimary) ...[
                                          const SizedBox(width: 6.0),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                                            decoration: BoxDecoration(
                                              color: cs.primary.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(6.0),
                                            ),
                                            child: Text(
                                              'PRIMARY',
                                              style: TextStyle(
                                                fontSize: 9.0,
                                                fontWeight: FontWeight.w800,
                                                color: cs.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (contact.relation.isNotEmpty) ...[
                                          const SizedBox(width: 6.0),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                                            decoration: BoxDecoration(
                                              color: cs.outline.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(6.0),
                                            ),
                                            child: Text(
                                              contact.relation,
                                              style: TextStyle(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w500,
                                                color: cs.onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2.0),
                                    Text(
                                      contact.phone,
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Call Button
                              InkWell(
                                onTap: () => _launchDialer(contact.phone),
                                borderRadius: BorderRadius.circular(20.0),
                                child: Container(
                                  padding: const EdgeInsets.all(9.0),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF00A82D),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.call_rounded, color: Colors.white, size: 17.0),
                                ),
                              ),
                              const SizedBox(width: 6.0),
                              // Delete Button
                              IconButton(
                                icon: Icon(Icons.delete_outline_rounded, size: 20.0, color: cs.error),
                                onPressed: () => _confirmDeleteContact(contact),
                                tooltip: 'Remove Contact',
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 22.0),

                // 3. Current Location Section (Real GPS Data)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text('??', style: TextStyle(fontSize: 16.0)),
                        const SizedBox(width: 6.0),
                        Text(
                          'Current Location',
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.refresh_rounded, size: 18.0, color: cs.primary),
                      onPressed: () {
                        ref.read(sosLocationProvider.notifier).fetchLocation();
                      },
                      tooltip: 'Refresh Location',
                    ),
                  ],
                ),
                const SizedBox(height: 6.0),

                locationAsync.when(
                  loading: () => Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: cs.outline.withValues(alpha: 0.5), width: 0.8),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20.0,
                          height: 20.0,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(width: 14.0),
                        Text(
                          'Fetching real GPS location...',
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  error: (error, _) => Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: AppColors.sosRed.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: AppColors.sosRed.withValues(alpha: 0.4), width: 0.8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_off_rounded, color: AppColors.sosRed, size: 24.0),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Location Error',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.sosRed,
                                ),
                              ),
                              const SizedBox(height: 2.0),
                              Text(
                                error.toString(),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.sosRed,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          onPressed: () {
                            ref.read(sosLocationProvider.notifier).fetchLocation();
                          },
                          child: const Text(
                            'RETRY',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  data: (location) {
                    if (!location.isSuccess) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: AppColors.sosRed.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(color: AppColors.sosRed.withValues(alpha: 0.4), width: 0.8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.location_off_rounded, color: AppColors.sosRed, size: 24.0),
                            const SizedBox(width: 12.0),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    location.locationTitle.isNotEmpty ? location.locationTitle : 'Location Unavailable',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.sosRed,
                                    ),
                                  ),
                                  const SizedBox(height: 2.0),
                                  Text(
                                    location.errorMessage ?? location.fullAddress,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.sosRed,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                              onPressed: () {
                                ref.read(sosLocationProvider.notifier).fetchLocation();
                              },
                              child: const Text(
                                'RETRY',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14.0),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(color: cs.outline.withValues(alpha: 0.5), width: 0.8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            color: cs.primary,
                            size: 24.0,
                          ),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  location.locationTitle,
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2.0),
                                Text(
                                  location.fullAddress,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: cs.primaryContainer,
                              foregroundColor: cs.primary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                            ),
                            onPressed: () => _launchMap(location),
                            child: const Text(
                              'View on Map',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22.0),

                // 4. Safety Tips Section
                Row(
                  children: [
                    Icon(Icons.shield_outlined, size: 18.0, color: cs.primary),
                    const SizedBox(width: 8.0),
                    Text(
                      'Safety Tips',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10.0),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(color: cs.outline.withValues(alpha: 0.5), width: 0.8),
                  ),
                  child: const Column(
                    children: [
                      _SafetyTipItem(tip: 'Stay calm and assess your surroundings.'),
                      SizedBox(height: 10.0),
                      _SafetyTipItem(tip: 'Move to a safe location away from traffic if possible.'),
                      SizedBox(height: 10.0),
                      _SafetyTipItem(tip: 'Turn on your vehicle hazard warning lights.'),
                      SizedBox(height: 10.0),
                      _SafetyTipItem(tip: 'Keep a safe distance from oncoming vehicles.'),
                      SizedBox(height: 10.0),
                      _SafetyTipItem(tip: 'Share your live location with trusted emergency contacts.'),
                    ],
                  ),
                ),
                const SizedBox(height: 24.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SafetyTipItem extends StatelessWidget {
  final String tip;
  const _SafetyTipItem({required this.tip});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4.0),
          width: 6.0,
          height: 6.0,
          decoration: BoxDecoration(
            color: cs.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10.0),
        Expanded(
          child: Text(
            tip,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.3,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
