import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/address/presentation/widgets/address_card_widget.dart';
import 'package:yathra_care/features/address/presentation/widgets/enter_address_modal_sheet.dart';
import 'package:yathra_care/features/profile/presentation/providers/profile_providers.dart';

class SelectAddressBottomSheet extends ConsumerStatefulWidget {
  const SelectAddressBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SelectAddressBottomSheet(),
    );
  }

  @override
  ConsumerState<SelectAddressBottomSheet> createState() =>
      _SelectAddressBottomSheetState();
}

class _SelectAddressBottomSheetState
    extends ConsumerState<SelectAddressBottomSheet>
    with WidgetsBindingObserver {
  String _searchQuery = '';
  LocationState? _locationFetchState; // null = idle

  @override
  void initState() {
    super.initState();
    // Register observer to detect when user returns from Location Settings
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Auto-retry when app resumes (user may have just enabled Location Services)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _locationFetchState == LocationState.serviceDisabled) {
      _fetchAndSetCurrentLocation();
    }
  }

  Future<void> _fetchAndSetCurrentLocation() async {
    if (_locationFetchState == LocationState.loading) return;
    setState(() {
      _locationFetchState = LocationState.loading;
    });

    const locationService = LocationService();
    final result = await locationService.fetchCurrentLocationAndAddress();

    if (!mounted) return;

    setState(() {
      _locationFetchState = result.locationState;
    });

    if (result.locationState == LocationState.success) {
      final locText = result.locationTitle.isNotEmpty
          ? '${result.locationTitle}, ${result.fullAddress}'
          : result.fullAddress;
      ref.read(selectedAddressProvider.notifier).state = locText;
      setState(() {
        _locationFetchState = null;
      });
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    }
  }

  /// Shows the edit primary address sheet. Mirrors profile_screen's implementation.
  void _showEditPrimaryAddressSheet(BuildContext ctx) {
    final cs = Theme.of(ctx).colorScheme;
    final currentAddress = ref.read(personalAddressProvider);
    final houseCtrl = TextEditingController(text: currentAddress.houseName);
    final streetCtrl = TextEditingController(text: currentAddress.street);
    final cityCtrl = TextEditingController(text: currentAddress.city);
    final stateCtrl = TextEditingController(text: currentAddress.state);
    final pincodeCtrl = TextEditingController(text: currentAddress.pincode);

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20.0,
            right: 20.0,
            top: 20.0,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24.0,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Primary Address',
                  style: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 6.0),
                Text(
                  'This address is your profile personal address.',
                  style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 16.0),
                _buildTextField(houseCtrl, 'House / Building Name *',
                    'e.g. Nellikal House'),
                const SizedBox(height: 12.0),
                _buildTextField(streetCtrl, 'Street / Area *',
                    'e.g. Vengode Road, Kazhakootam'),
                const SizedBox(height: 12.0),
                _buildTextField(cityCtrl, 'City *', 'e.g. Trivandrum'),
                const SizedBox(height: 12.0),
                _buildTextField(stateCtrl, 'State *', 'e.g. Kerala'),
                const SizedBox(height: 12.0),
                _buildTextField(pincodeCtrl, 'Pincode *', 'e.g. 695026',
                    inputType: TextInputType.number),
                const SizedBox(height: 20.0),
                SizedBox(
                  width: double.infinity,
                  height: 48.0,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    onPressed: () {
                      if (houseCtrl.text.trim().isEmpty ||
                          streetCtrl.text.trim().isEmpty ||
                          cityCtrl.text.trim().isEmpty ||
                          stateCtrl.text.trim().isEmpty ||
                          pincodeCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(sheetCtx).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Please fill in all address fields.')),
                        );
                        return;
                      }
                      final updated = UserPersonalAddressState(
                        houseName: houseCtrl.text.trim(),
                        street: streetCtrl.text.trim(),
                        city: cityCtrl.text.trim(),
                        state: stateCtrl.text.trim(),
                        pincode: pincodeCtrl.text.trim(),
                      );
                      ref.read(personalAddressProvider.notifier).state =
                          updated;
                      Navigator.pop(sheetCtx);
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'Primary address updated successfully!')),
                      );
                    },
                    child: const Text('Save Address',
                        style: TextStyle(
                            fontSize: 15.0, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String label,
    String hint, {
    TextInputType inputType = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: inputType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allAddresses = ref.watch(addressesProvider);
    final primaryAddress = ref.watch(personalAddressProvider);
    final maxModalHeight = MediaQuery.of(context).size.height * 0.85;

    final filteredAddresses = allAddresses.where((addr) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return addr.name.toLowerCase().contains(q) ||
          addr.fullAddress.toLowerCase().contains(q) ||
          (addr.pincode != null && addr.pincode!.contains(q));
    }).toList();

    return Container(
      constraints: BoxConstraints(maxHeight: maxModalHeight),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ───────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select Your Address',
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: cs.onSurface),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),

              // ── Search Bar ───────────────────────────────────────────────
              Container(
                height: 48.0,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: cs.outline, width: 0.8),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12.0),
                    Icon(Icons.search_rounded,
                        color: cs.onSurfaceVariant, size: 20.0),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: TextField(
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search for Name, Area, Street, Pincode',
                          hintStyle: TextStyle(
                              fontSize: 13.0, color: cs.onSurfaceVariant),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          filled: false,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12.0),
                        ),
                        style: TextStyle(fontSize: 14.0, color: cs.onSurface),
                      ),
                    ),
                    Container(
                      width: 48.0,
                      height: 48.0,
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(9.0),
                          bottomRight: Radius.circular(9.0),
                        ),
                      ),
                      child: Icon(Icons.search_rounded,
                          color: cs.onPrimary, size: 22.0),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),

              // ── Use My Current Location ───────────────────────────────────
              _buildLocationButton(context, cs),

              const SizedBox(height: 16.0),

              // ── Primary Address Section ───────────────────────────────────
              Text(
                'Primary Address',
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurfaceVariant,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 8.0),
              _buildPrimaryAddressCard(context, cs, primaryAddress),

              const SizedBox(height: 16.0),

              // ── Saved Addresses Header ────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Saved Addresses',
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final newAddr =
                          await EnterAddressModalSheet.show(context);
                      if (newAddr != null) {
                        ref
                            .read(addressesProvider.notifier)
                            .addAddress(newAddr);
                      }
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      '+ Add New',
                      style: TextStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),

              // ── Saved Address List ────────────────────────────────────────
              Flexible(
                child: filteredAddresses.isEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 24.0),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.location_off_outlined,
                                size: 36.0, color: cs.onSurfaceVariant.withAlpha(120)),
                            const SizedBox(height: 8.0),
                            Text(
                              allAddresses.isEmpty
                                  ? 'No saved addresses yet'
                                  : 'No matching addresses found',
                              style: TextStyle(
                                fontSize: 13.0,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredAddresses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                  itemBuilder: (context, index) {
                    final item = filteredAddresses[index];
                    return AddressCardWidget(
                      address: item,
                      onTap: () {
                        ref.read(selectedAddressModelProvider.notifier).state = item;
                        ref.read(selectedAddressProvider.notifier).state =
                            '${item.name}, ${item.fullAddress}';
                        Navigator.pop(context);
                      },
                      onEdit: () async {
                        final updated = await EnterAddressModalSheet.show(
                          context,
                          initialAddress: item,
                        );
                        if (updated != null) {
                          final currentSelected =
                              ref.read(selectedAddressProvider);
                          final oldSelectedString =
                              '${item.name}, ${item.fullAddress}';
                          ref
                              .read(addressesProvider.notifier)
                              .updateAddress(updated);
                          if (currentSelected == oldSelectedString) {
                            ref.read(selectedAddressProvider.notifier).state =
                                '${updated.name}, ${updated.fullAddress}';
                          }
                        }
                      },
                      onDelete: () {
                        ref
                            .read(addressesProvider.notifier)
                            .deleteAddress(item.id);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 12.0),
            ],
          ),
        ),
      ),
    );
  }

  /// Primary address card — always derived from personalAddressProvider.
  Widget _buildPrimaryAddressCard(
    BuildContext context,
    ColorScheme cs,
    UserPersonalAddressState addr,
  ) {
    final fullText =
        '${addr.houseName}, ${addr.street}, ${addr.city}, ${addr.state} - ${addr.pincode}';
    return InkWell(
      onTap: () {
        ref.read(selectedAddressModelProvider.notifier).state = AddressModel(
          id: 'primary',
          addressLine1: addr.houseName,
          addressLine2: addr.street,
          city: addr.city,
          state: addr.state,
          pincode: addr.pincode,
        );
        ref.read(selectedAddressProvider.notifier).state = fullText;
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
              color: cs.primary.withAlpha(80), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 38.0,
              height: 38.0,
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.home_rounded, color: cs.onPrimary, size: 20.0),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${addr.houseName}, ${addr.street}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    '${addr.city}, ${addr.state} - ${addr.pincode}',
                    style: TextStyle(
                      fontSize: 12.0,
                      color: cs.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8.0),
            // Edit button — syncs to Profile screen via shared provider
            InkWell(
              onTap: () => _showEditPrimaryAddressSheet(context),
              borderRadius: BorderRadius.circular(8.0),
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Icon(Icons.edit_rounded,
                    size: 18.0, color: cs.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Location button with full state handling.
  Widget _buildLocationButton(BuildContext context, ColorScheme cs) {
    final state = _locationFetchState;

    // ── Loading ────────────────────────────────────────────────────────────
    if (state == LocationState.loading) {
      return Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 20.0,
              height: 20.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: cs.primary,
              ),
            ),
            const SizedBox(width: 12.0),
            Text(
              'Fetching your location...',
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
                color: cs.primary,
              ),
            ),
          ],
        ),
      );
    }

    // ── Service Disabled ────────────────────────────────────────────────────
    if (state == LocationState.serviceDisabled) {
      return Container(
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: cs.errorContainer.withAlpha(60),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: cs.error.withAlpha(80), width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_off_rounded, color: cs.error, size: 20.0),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    'Location is turned off.',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cs.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            Text(
              'Please enable Location Services to fetch your current location.',
              style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 10.0),
            SizedBox(
              width: double.infinity,
              height: 38.0,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Geolocator.openLocationSettings();
                  // Auto-retry handled via didChangeAppLifecycleState
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                icon: const Icon(Icons.settings_rounded, size: 16.0),
                label: const Text('Enable Location',
                    style: TextStyle(
                        fontSize: 13.0, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      );
    }

    // ── Permission Denied ─────────────────────────────────────────────────
    if (state == LocationState.permissionDenied) {
      return Container(
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: cs.errorContainer.withAlpha(60),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: cs.error.withAlpha(80), width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.gpp_bad_rounded, color: cs.error, size: 20.0),
                const SizedBox(width: 8.0),
                Text(
                  'Location permission denied.',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: cs.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10.0),
            SizedBox(
              width: double.infinity,
              height: 38.0,
              child: OutlinedButton.icon(
                onPressed: _fetchAndSetCurrentLocation,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: cs.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                icon: Icon(Icons.refresh_rounded, size: 16.0, color: cs.primary),
                label: Text('Try Again',
                    style: TextStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w600,
                        color: cs.primary)),
              ),
            ),
          ],
        ),
      );
    }

    // ── Permanently Denied ─────────────────────────────────────────────────
    if (state == LocationState.permanentlyDenied) {
      return Container(
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: cs.errorContainer.withAlpha(60),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: cs.error.withAlpha(80), width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lock_rounded, color: cs.error, size: 20.0),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    'Permission permanently denied.',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cs.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            Text(
              'Please enable location permission in App Settings.',
              style: TextStyle(fontSize: 12.0, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 10.0),
            SizedBox(
              width: double.infinity,
              height: 38.0,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Geolocator.openAppSettings();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                icon: const Icon(Icons.app_settings_alt_rounded, size: 16.0),
                label: const Text('Open App Settings',
                    style: TextStyle(
                        fontSize: 13.0, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      );
    }

    // ── Error ─────────────────────────────────────────────────────────────
    if (state == LocationState.error) {
      return InkWell(
        onTap: _fetchAndSetCurrentLocation,
        borderRadius: BorderRadius.circular(12.0),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          decoration: BoxDecoration(
            color: cs.errorContainer.withAlpha(60),
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: cs.error.withAlpha(80), width: 1.0),
          ),
          child: Row(
            children: [
              Icon(Icons.refresh_rounded, color: cs.error, size: 20.0),
              const SizedBox(width: 10.0),
              Expanded(
                child: Text(
                  'Could not fetch location. Tap to retry.',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: cs.error,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ── Idle (default) ─────────────────────────────────────────────────────
    return InkWell(
      onTap: _fetchAndSetCurrentLocation,
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Row(
          children: [
            Icon(Icons.my_location_rounded, color: cs.primary, size: 20.0),
            const SizedBox(width: 10.0),
            Expanded(
              child: Text(
                'Use my current location',
                style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w600,
                  color: cs.primary,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.primary, size: 20.0),
          ],
        ),
      ),
    );
  }
}
