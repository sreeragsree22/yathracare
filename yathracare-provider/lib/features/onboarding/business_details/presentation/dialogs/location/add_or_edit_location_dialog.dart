import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/business_map_picker_sheet.dart';

/// Dialog for adding or editing a business branch / location.
class AddOrEditLocationDialog extends StatefulWidget {
  final LocationItemModel? locationToEdit;
  final String defaultAddress;
  final String defaultLandmark;
  final String defaultContact;
  final String defaultWhatsapp;
  final String defaultServiceArea;
  final bool showServiceArea;
  final ValueChanged<LocationItemModel> onSave;

  const AddOrEditLocationDialog({
    super.key,
    this.locationToEdit,
    required this.defaultAddress,
    this.defaultLandmark = '',
    required this.defaultContact,
    required this.defaultWhatsapp,
    required this.defaultServiceArea,
    this.showServiceArea = true,
    required this.onSave,
  });

  @override
  State<AddOrEditLocationDialog> createState() =>
      _AddOrEditLocationDialogState();
}

class _AddOrEditLocationDialogState extends State<AddOrEditLocationDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addrCtrl;
  late final TextEditingController _landmarkCtrl;
  late final TextEditingController _contactCtrl;
  late final TextEditingController _whatsappCtrl;
  late String _selectedArea;
  late int _staffCount;
  double? _latitude;
  double? _longitude;

  bool get _isEditing => widget.locationToEdit != null;
  bool get _isPrimary => widget.locationToEdit?.isPrimary ?? false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(
        text: widget.locationToEdit?.name ??
            (_isPrimary ? 'Primary Location' : ''));
    _addrCtrl = TextEditingController(
        text: widget.locationToEdit?.address ??
            (_isPrimary ? widget.defaultAddress : ''));
    _landmarkCtrl = TextEditingController(
        text: widget.locationToEdit?.landmark ??
            (_isPrimary ? widget.defaultLandmark : ''));
    _contactCtrl = TextEditingController(
        text: widget.locationToEdit?.contactNumber ?? widget.defaultContact);
    _whatsappCtrl = TextEditingController(
        text: widget.locationToEdit?.whatsappNumber ?? widget.defaultWhatsapp);
    _selectedArea =
        widget.locationToEdit?.serviceArea ?? widget.defaultServiceArea;
    _staffCount = widget.locationToEdit?.staffCount ?? 2;
    _latitude = widget.locationToEdit?.latitude;
    _longitude = widget.locationToEdit?.longitude;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addrCtrl.dispose();
    _landmarkCtrl.dispose();
    _contactCtrl.dispose();
    _whatsappCtrl.dispose();
    super.dispose();
  }

  Widget _buildFieldLabel(String label, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          label,
          style: AppTextStyles.inputLabel(color: AppColors.textPrimary)
              .copyWith(fontSize: 11.5),
        ),
        if (isRequired) ...[
          const SizedBox(width: 3),
          const Text('*',
              style: TextStyle(
                  color: AppColors.error,
                  fontSize: 13,
                  fontWeight: FontWeight.bold)),
        ],
      ],
    );
  }

  Widget _buildInputBox({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
          .copyWith(fontSize: 12),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTextStyles.inputHint(color: AppColors.textHint)
            .copyWith(fontSize: 11.5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.add_location_alt_outlined,
                size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _isEditing
                  ? (_isPrimary
                      ? 'Edit Primary Location'
                      : 'Edit Location / Branch')
                  : 'Add Another Location / Branch',
              style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                  .copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldLabel('Branch / Location Name', isRequired: true),
              const SizedBox(height: 5),
              _buildInputBox(
                controller: _nameCtrl,
                hintText: 'e.g. Kaloor Branch, Edappally Hub',
              ),
              const SizedBox(height: 12),
              _buildFieldLabel(
                  _isPrimary ? 'Primary Address' : 'Branch Address',
                  isRequired: true),
              const SizedBox(height: 5),
              _buildInputBox(
                controller: _addrCtrl,
                hintText: 'Shop 4, Metro Pillar 320, Kaloor, Kochi',
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              _buildFieldLabel('Landmark', isRequired: false),
              const SizedBox(height: 5),
              _buildInputBox(
                controller: _landmarkCtrl,
                hintText: 'e.g. Near Metro Pillar 320 / Opposite City Mall',
              ),
              const SizedBox(height: 8),
              BusinessLocationMapCard(
                latitude: _latitude,
                longitude: _longitude,
                address: _addrCtrl.text.isNotEmpty ? _addrCtrl.text : null,
                isRequired: false,
                onPickLocation: () async {
                  final result = await showBusinessMapPicker(
                    context: context,
                    initialLatitude: _latitude,
                    initialLongitude: _longitude,
                    initialAddress: _addrCtrl.text.trim(),
                  );
                  if (result != null) {
                    setState(() {
                      _latitude = result.latitude;
                      _longitude = result.longitude;
                      if (_addrCtrl.text.trim().isEmpty &&
                          result.formattedAddress != null) {
                        _addrCtrl.text = result.formattedAddress!;
                      }
                    });
                  }
                },
                onClearLocation: () {
                  setState(() {
                    _latitude = null;
                    _longitude = null;
                  });
                },
              ),
              const SizedBox(height: 12),
              _buildFieldLabel('Branch Contact Number'),
              const SizedBox(height: 5),
              _buildInputBox(
                controller: _contactCtrl,
                hintText: '9876543210',
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
              ),
              const SizedBox(height: 12),
              _buildFieldLabel('Branch WhatsApp Number'),
              const SizedBox(height: 5),
              _buildInputBox(
                controller: _whatsappCtrl,
                hintText: '9876543210',
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
              ),
              const SizedBox(height: 12),
              if (widget.showServiceArea) ...[
                _buildFieldLabel('Branch Service Radius', isRequired: true),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final area in ['5km', '10km', '20km', '50km']) ...[
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedArea = area),
                          child: Container(
                            height: 32,
                            decoration: BoxDecoration(
                              color: _selectedArea == area
                                  ? AppColors.primary
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _selectedArea == area
                                    ? AppColors.primary
                                    : AppColors.inputBorder,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              area,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: _selectedArea == area
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dedicated Staff Count',
                        style: AppTextStyles.inputLabel(
                                color: AppColors.textPrimary)
                            .copyWith(fontSize: 11.5),
                      ),
                      Text(
                        'Staff assigned to this location',
                        style: AppTextStyles.caption(
                                color: AppColors.textSecondary)
                            .copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline,
                            size: 20, color: AppColors.primary),
                        visualDensity: VisualDensity.compact,
                        onPressed: _staffCount > 1
                            ? () => setState(() => _staffCount--)
                            : null,
                      ),
                      Text(
                        '$_staffCount',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline,
                            size: 20, color: AppColors.primary),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => setState(() => _staffCount++),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            final name = _nameCtrl.text.trim();
            final addr = _addrCtrl.text.trim();
            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Please enter location/branch name'),
                    backgroundColor: AppColors.error),
              );
              return;
            }
            if (addr.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Please enter branch address'),
                    backgroundColor: AppColors.error),
              );
              return;
            }

            final newLoc = LocationItemModel(
              id: widget.locationToEdit?.id ??
                  (_isPrimary
                      ? 'loc_1'
                      : 'loc_${DateTime.now().millisecondsSinceEpoch}'),
              name: name,
              address: addr,
              landmark: _landmarkCtrl.text.trim(),
              contactNumber: _contactCtrl.text.trim(),
              whatsappNumber: _whatsappCtrl.text.trim(),
              serviceArea: widget.showServiceArea ? _selectedArea : '',
              staffCount: _staffCount,
              isPrimary: _isPrimary,
              photos: widget.locationToEdit?.photos ?? const [],
              isDocumentVerified: true,
              availableServices:
                  widget.locationToEdit?.availableServices ?? const [],
              latitude: _latitude,
              longitude: _longitude,
            );

            widget.onSave(newLoc);
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 1,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: Text(
            _isEditing ? 'Save Changes' : 'Add Location',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
