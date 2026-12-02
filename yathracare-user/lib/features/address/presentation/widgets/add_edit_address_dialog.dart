import 'package:flutter/material.dart';
import 'package:yathra_care/features/address/domain/models/address_model.dart';

class AddEditAddressDialog extends StatefulWidget {
  final AddressModel? initialAddress;

  const AddEditAddressDialog({super.key, this.initialAddress});

  @override
  State<AddEditAddressDialog> createState() => _AddEditAddressDialogState();
}

class _AddEditAddressDialogState extends State<AddEditAddressDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialAddress?.name ?? '');
    _addressController =
        TextEditingController(text: widget.initialAddress?.fullAddress ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isEditing = widget.initialAddress != null;

    // Dialog background, shape and title color all come from ThemeData.dialogTheme.
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      // Remove hardcoded background — let ThemeData.dialogTheme handle it.
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Edit Address' : 'Add New Address',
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
              TextField(
                controller: _nameController,
                style: TextStyle(color: cs.onSurface),
                decoration: InputDecoration(
                  labelText: 'Name',
                  hintText: 'e.g. Remya',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                ),
              ),
              const SizedBox(height: 16.0),
              TextField(
                controller: _addressController,
                maxLines: 3,
                style: TextStyle(color: cs.onSurface),
                decoration: InputDecoration(
                  labelText: 'Full Address',
                  hintText: 'e.g. House Name, Street, Area, Pincode',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                ),
              ),
              const SizedBox(height: 24.0),
              SizedBox(
                width: double.infinity,
                height: 48.0,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  onPressed: () {
                    final name = _nameController.text.trim();
                    final address = _addressController.text.trim();
                    if (name.isEmpty || address.isEmpty) return;

                    final result = AddressModel(
                      id: widget.initialAddress?.id ??
                          DateTime.now().millisecondsSinceEpoch.toString(),
                      label: name,
                      addressLine1: address,
                    );
                    Navigator.pop(context, result);
                  },
                  child: Text(
                    isEditing ? 'Save Changes' : 'Add Address',
                    style: const TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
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
