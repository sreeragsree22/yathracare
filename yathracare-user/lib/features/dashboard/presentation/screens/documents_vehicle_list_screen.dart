import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/core/widgets/vehicle_image_widget.dart';
import 'package:yathra_care/features/dashboard/presentation/screens/vehicle_documents_screen.dart';
import 'package:yathra_care/features/dashboard/presentation/widgets/add_vehicle_bottom_sheet.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/profile/presentation/providers/profile_providers.dart';
import 'package:yathra_care/features/vehicles/providers/user_vehicles_providers.dart';

class DocumentsVehicleListScreen extends ConsumerStatefulWidget {
  const DocumentsVehicleListScreen({super.key});

  @override
  ConsumerState<DocumentsVehicleListScreen> createState() => _DocumentsVehicleListScreenState();
}

class _DocumentsVehicleListScreenState extends ConsumerState<DocumentsVehicleListScreen> {
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userVehiclesProvider.notifier).loadVehicles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final vehiclesList = ref.watch(userVehiclesListProvider);

    final filteredVehicles = vehiclesList.where((v) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return v.name.toLowerCase().contains(q) ||
          v.regNumber.toLowerCase().contains(q) ||
          v.specs.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: _isSearching
            ? TextField(
                autofocus: true,
                style: TextStyle(color: cs.onSurface),
                decoration: InputDecoration(
                  hintText: 'Search vehicle...',
                  hintStyle: TextStyle(color: cs.onSurfaceVariant),
                  border: InputBorder.none,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              )
            : Text(
                'Documents',
                style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search, color: cs.onSurface),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8.0),

            // Header Row: My Vehicle & + Add New
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.directions_car_rounded, color: AppColors.primary, size: 22.0),
                      const SizedBox(width: 8.0),
                      Text(
                        'My Vehicle',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => AddVehicleBottomSheet.show(context),
                    child: const Text(
                      '+ Add New',
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 6.0),

            // Vehicles List
            Expanded(
              child: filteredVehicles.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.directions_car_outlined, size: 48.0, color: cs.onSurfaceVariant),
                          const SizedBox(height: 12.0),
                          Text(
                            vehiclesList.isEmpty ? 'No vehicles added yet' : 'No matching vehicles found',
                            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14.0),
                          ),
                          const SizedBox(height: 12.0),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => AddVehicleBottomSheet.show(context),
                            icon: const Icon(Icons.add, size: 18.0),
                            label: const Text('Add New Vehicle'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      itemCount: filteredVehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle = filteredVehicles[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14.0),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14.0),
                            border: Border.all(color: cs.outline.withAlpha(76)),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14.0),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VehicleDocumentsScreen(vehicleId: vehicle.id),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Vehicle Image
                                  VehicleImageWidget(
                                    customImageFile: vehicle.customImageFile,
                                    networkImageUrl: vehicle.networkImageUrl,
                                    width: 100.0,
                                    height: 70.0,
                                    iconSize: 32.0,
                                  ),
                                  const SizedBox(width: 14.0),

                                  // Vehicle Details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          vehicle.name,
                                          style: TextStyle(
                                            fontSize: 15.0,
                                            fontWeight: FontWeight.bold,
                                            color: cs.onSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4.0),
                                        Text(
                                          vehicle.regNumber,
                                          style: TextStyle(
                                            fontSize: 13.0,
                                            fontWeight: FontWeight.w600,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                        const SizedBox(height: 6.0),
                                        Text(
                                          vehicle.specs,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Trash Delete Icon
                                  IconButton(
                                    icon: Icon(Icons.delete_outline_rounded, color: cs.onSurface),
                                    onPressed: () {
                                      _showDeleteVehicleDialog(context, vehicle);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentTab,
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
          Navigator.pop(context);
        },
        onTapSos: () {},
      ),
    );
  }

  void _showDeleteVehicleDialog(BuildContext context, ProfileVehicleState vehicle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Vehicle?'),
        content: Text('Are you sure you want to delete\n${vehicle.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.sosRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);

              final currentList = List<ProfileVehicleState>.from(ref.read(userVehiclesListProvider));
              currentList.removeWhere((v) => v.id == vehicle.id);
              ref.read(userVehiclesListProvider.notifier).state = currentList;

              final active = ref.read(profileVehicleProvider);
              if (currentList.isEmpty) {
                ref.read(profileVehicleProvider.notifier).state = const ProfileVehicleState(
                  id: '',
                  name: '',
                  regNumber: '',
                  specs: '',
                );
              } else if (active.id == vehicle.id) {
                ref.read(profileVehicleProvider.notifier).state = currentList.first;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Vehicle deleted successfully')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
