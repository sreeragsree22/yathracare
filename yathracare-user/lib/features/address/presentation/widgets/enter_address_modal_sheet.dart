import 'package:flutter/material.dart';
import 'package:yathra_care/features/address/domain/models/address_model.dart';

class EnterAddressModalSheet extends StatefulWidget {
  final AddressModel? initialAddress;

  const EnterAddressModalSheet({super.key, this.initialAddress});

  static Future<AddressModel?> show(BuildContext context, {AddressModel? initialAddress}) {
    return showModalBottomSheet<AddressModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EnterAddressModalSheet(initialAddress: initialAddress),
    );
  }

  @override
  State<EnterAddressModalSheet> createState() => _EnterAddressModalSheetState();
}

class _EnterAddressModalSheetState extends State<EnterAddressModalSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _houseNoController;
  late final TextEditingController _areaController;
  late final TextEditingController _landmarkController;
  late final TextEditingController _pincodeController;
  late final TextEditingController _cityController;

  String? _selectedState = 'Select';

  final List<String> _keralaStates = const [
    'Select',
    'Kerala',
    'Tamil Nadu',
    'Karnataka',
    'Andhra Pradesh',
    'Telangana',
    'Maharashtra',
    'Delhi',
  ];

  @override
  void initState() {
    super.initState();
    final addr = widget.initialAddress;
    _nameController = TextEditingController(text: addr?.name ?? '');
    _mobileController = TextEditingController(text: addr?.mobileNumber ?? '');
    _houseNoController = TextEditingController(text: addr?.houseNo ?? '');
    _areaController = TextEditingController(text: addr?.area ?? '');
    _landmarkController = TextEditingController(text: addr?.landmark ?? '');
    _pincodeController = TextEditingController(text: addr?.pincode ?? '');
    _cityController = TextEditingController(text: addr?.city ?? '');
    _selectedState = addr?.state ?? 'Select';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _houseNoController.dispose();
    _areaController.dispose();
    _landmarkController.dispose();
    _pincodeController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _onSave() {
    final name = _nameController.text.trim();
    final houseNo = _houseNoController.text.trim();
    final area = _areaController.text.trim();
    final city = _cityController.text.trim();
    final pincode = _pincodeController.text.trim();

    if (name.isEmpty) return;

    final fullAddrParts = [
      if (houseNo.isNotEmpty) houseNo,
      if (area.isNotEmpty) area,
      if (city.isNotEmpty) city,
      if (pincode.isNotEmpty) pincode,
    ];

    final fullAddress = fullAddrParts.isNotEmpty
        ? fullAddrParts.join(', ')
        : (widget.initialAddress?.fullAddress ?? 'Nellikkal House , Opposite Service Bank, Pananvila');

    final result = AddressModel(
      id: widget.initialAddress?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      label: name,
      addressLine1: fullAddress,
      mobileNumber: _mobileController.text.trim(),
      houseNo: houseNo,
      area: area,
      landmark: _landmarkController.text.trim(),
      pincode: pincode,
      city: city,
      state: (_selectedState == null || _selectedState == 'Select') ? 'Kerala' : _selectedState!,
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                Text(
                    'Enter Your Address',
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
              const SizedBox(height: 16.0),
              _buildInputField(
                label: 'Enter Your Name',
                controller: _nameController,
              ),
              const SizedBox(height: 14.0),
              _buildInputField(
                label: 'Mobile Number',
                controller: _mobileController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 14.0),
              _buildInputField(
                label: 'Flat, House no, Building, Company, Apartment Name',
                controller: _houseNoController,
              ),
              const SizedBox(height: 14.0),
              _buildInputField(
                label: 'Area, Street,Village',
                controller: _areaController,
              ),
              const SizedBox(height: 14.0),
              _buildInputField(
                label: 'Landmark',
                controller: _landmarkController,
              ),
              const SizedBox(height: 14.0),
              Row(
                children: [
                  Expanded(
                    child: _buildInputField(
                      label: 'Pincode',
                      controller: _pincodeController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 14.0),
                  Expanded(
                    child: _buildInputField(
                      label: 'Town/City',
                      controller: _cityController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14.0),
              Text(
                'State',
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6.0),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: cs.outline, width: 0.8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedState,
                    isExpanded: true,
                    dropdownColor: cs.surface,
                    icon: Icon(Icons.arrow_drop_down, color: cs.onSurfaceVariant),
                    items: _keralaStates.map((st) {
                      return DropdownMenuItem<String>(
                        value: st,
                        child: Text(
                          st,
                          style: TextStyle(
                            fontSize: 14.0,
                            color: st == 'Select' ? cs.onSurfaceVariant : cs.onSurface,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedState = val);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24.0),
              SizedBox(
                width: double.infinity,
                height: 50.0,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25.0),
                    ),
                  ),
                  onPressed: _onSave,
                  child: const Text(
                    'Save Address',
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.0,
            fontWeight: FontWeight.w500,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6.0),
        Container(
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: cs.outline, width: 0.8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
              color: cs.onSurface,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              isDense: true,
              filled: false,
              contentPadding: EdgeInsets.symmetric(vertical: 12.0),
            ),
          ),
        ),
      ],
    );
  }
}
