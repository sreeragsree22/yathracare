class LocationItemModel {
  const LocationItemModel({
    required this.id,
    this.name = 'Primary Location',
    this.address = '123, MG Road, Kochi, Kerala- 682016',
    this.landmark = '',
    this.serviceArea = '10km',
    this.contactNumber = '',
    this.whatsappNumber = '',
    this.staffCount = 2,
    this.mechanicCount = 2,
    this.towingVehicleCount = 2,
    this.driverCount = 1,
    this.fuelVanCount = 1,
    this.isPrimary = false,
    this.photos = const [],
    this.isDocumentVerified = true,
    this.availableServices = const [],
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final String address;
  final String landmark;
  final String serviceArea;
  final String contactNumber;
  final String whatsappNumber;
  final int staffCount;
  final int mechanicCount;
  final int towingVehicleCount;
  final int driverCount;
  final int fuelVanCount;
  final bool isPrimary;
  final List<String> photos;
  final bool isDocumentVerified;
  final List<String> availableServices;
  final double? latitude;
  final double? longitude;

  LocationItemModel copyWith({
    String? id,
    String? name,
    String? address,
    String? landmark,
    String? serviceArea,
    String? contactNumber,
    String? whatsappNumber,
    int? staffCount,
    int? mechanicCount,
    int? towingVehicleCount,
    int? driverCount,
    int? fuelVanCount,
    bool? isPrimary,
    List<String>? photos,
    bool? isDocumentVerified,
    List<String>? availableServices,
    double? latitude,
    double? longitude,
    bool clearCoordinates = false,
  }) {
    return LocationItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      serviceArea: serviceArea ?? this.serviceArea,
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      staffCount: staffCount ?? this.staffCount,
      mechanicCount: mechanicCount ?? this.mechanicCount,
      towingVehicleCount: towingVehicleCount ?? this.towingVehicleCount,
      driverCount: driverCount ?? this.driverCount,
      fuelVanCount: fuelVanCount ?? this.fuelVanCount,
      isPrimary: isPrimary ?? this.isPrimary,
      photos: photos ?? this.photos,
      isDocumentVerified: isDocumentVerified ?? this.isDocumentVerified,
      availableServices: availableServices ?? this.availableServices,
      latitude: clearCoordinates ? null : (latitude ?? this.latitude),
      longitude: clearCoordinates ? null : (longitude ?? this.longitude),
    );
  }

  factory LocationItemModel.fromJson(Map<String, dynamic> json) {
    return LocationItemModel(
      id: json['id'] as String? ?? 'loc_1',
      name: json['name'] as String? ?? 'Primary Location',
      address: json['address'] as String? ?? '',
      landmark: json['landmark'] as String? ?? '',
      serviceArea: json['service_area'] as String? ?? '10km',
      contactNumber: json['contact_number'] as String? ?? '',
      whatsappNumber: json['whatsapp_number'] as String? ?? '',
      staffCount: json['staff_count'] as int? ?? 2,
      mechanicCount: json['mechanic_count'] as int? ?? 2,
      towingVehicleCount: json['towing_vehicle_count'] as int? ?? 2,
      driverCount: json['driver_count'] as int? ?? 1,
      fuelVanCount: json['fuel_van_count'] as int? ?? 1,
      isPrimary: json['is_primary'] as bool? ?? false,
      photos: (json['photos'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .where((p) => !p.startsWith('Photo '))
              .toList() ??
          const [],
      isDocumentVerified: json['is_document_verified'] as bool? ?? true,
      availableServices: (json['available_services'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'landmark': landmark,
      'service_area': serviceArea,
      'contact_number': contactNumber,
      'whatsapp_number': whatsappNumber,
      'staff_count': staffCount,
      'mechanic_count': mechanicCount,
      'towing_vehicle_count': towingVehicleCount,
      'driver_count': driverCount,
      'fuel_van_count': fuelVanCount,
      'is_primary': isPrimary,
      'photos': photos,
      'is_document_verified': isDocumentVerified,
      'available_services': availableServices,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class BusinessDetailsModel {
  const BusinessDetailsModel({
    this.businessName = '',
    this.ownerName = '',
    this.address = '',
    this.landmark = '',
    this.locations = const [
      LocationItemModel(
        id: 'loc_1',
        name: 'Primary Location',
        address: '123, MG Road, Kochi, Kerala- 682016',
        landmark: '',
      ),
    ],
    this.serviceArea = '10km',
    this.workingDays = 'Mon-Sun',
    this.workingHours = '09:00 AM - 09:00 PM',
    this.contactNumbers = const [],
    this.whatsappNumbers = const [],
    this.email = '',
    this.brands = const ['Maruti Suzuki', 'Hyundai'],
    this.latitude,
    this.longitude,
  });

  final String businessName;
  final String ownerName;
  final String address;
  final String landmark;
  final List<LocationItemModel> locations;
  final String serviceArea;
  final String workingDays;
  final String workingHours;
  final List<String> contactNumbers;
  final List<String> whatsappNumbers;
  final String email;
  final List<String> brands;
  final double? latitude;
  final double? longitude;

  String get contactNumber =>
      contactNumbers.isNotEmpty ? contactNumbers.first : '';
  String get whatsappNumber =>
      whatsappNumbers.isNotEmpty ? whatsappNumbers.first : '';

  BusinessDetailsModel copyWith({
    String? businessName,
    String? ownerName,
    String? address,
    String? landmark,
    List<LocationItemModel>? locations,
    String? serviceArea,
    String? workingDays,
    String? workingHours,
    List<String>? contactNumbers,
    List<String>? whatsappNumbers,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    List<String>? brands,
    double? latitude,
    double? longitude,
    bool clearCoordinates = false,
  }) {
    List<String>? effectiveContactNumbers = contactNumbers;
    if (contactNumber != null) {
      effectiveContactNumbers =
          contactNumber.trim().isEmpty ? const [] : [contactNumber.trim()];
    }
    List<String>? effectiveWhatsappNumbers = whatsappNumbers;
    if (whatsappNumber != null) {
      effectiveWhatsappNumbers =
          whatsappNumber.trim().isEmpty ? const [] : [whatsappNumber.trim()];
    }

    return BusinessDetailsModel(
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      locations: locations ?? this.locations,
      serviceArea: serviceArea ?? this.serviceArea,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      contactNumbers: effectiveContactNumbers ?? this.contactNumbers,
      whatsappNumbers: effectiveWhatsappNumbers ?? this.whatsappNumbers,
      email: email ?? this.email,
      brands: brands ?? this.brands,
      latitude: clearCoordinates ? null : (latitude ?? this.latitude),
      longitude: clearCoordinates ? null : (longitude ?? this.longitude),
    );
  }

  factory BusinessDetailsModel.fromJson(Map<String, dynamic> json) {
    return BusinessDetailsModel(
      businessName: json['business_name'] as String? ?? '',
      ownerName: json['owner_name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      landmark: json['landmark'] as String? ?? '',
      locations: (json['locations'] as List<dynamic>?)
              ?.map(
                  (e) => LocationItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [
            LocationItemModel(
              id: 'loc_1',
              name: 'Primary Location',
              address: '123, MG Road, Kochi, Kerala- 682016',
              landmark: '',
            ),
          ],
      serviceArea: json['service_area'] as String? ?? '10km',
      workingDays: json['working_days'] as String? ?? 'Mon-Sun',
      workingHours: json['working_hours'] as String? ?? '09:00 AM - 09:00 PM',
      contactNumbers: (json['contact_numbers'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['1234'],
      whatsappNumbers: (json['whatsapp_numbers'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['1234'],
      email: json['email'] as String? ?? '',
      brands: (json['brands'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['Maruti Suzuki', 'Hyundai'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'business_name': businessName,
      'owner_name': ownerName,
      'address': address,
      'landmark': landmark,
      'locations': locations.map((e) => e.toJson()).toList(),
      'service_area': serviceArea,
      'working_days': workingDays,
      'working_hours': workingHours,
      'contact_numbers': contactNumbers,
      'whatsapp_numbers': whatsappNumbers,
      'email': email,
      'brands': brands,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
