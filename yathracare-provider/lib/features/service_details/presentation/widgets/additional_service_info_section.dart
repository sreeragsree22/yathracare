import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class AdditionalServiceInfoSection extends StatelessWidget {
  const AdditionalServiceInfoSection({
    super.key,
    this.yearsOfExperience,
    this.customersServed,
    this.languages = const <String>[],
    this.paymentMethods = const <String>[],
    this.categorySpecificFields = const <String, dynamic>{},
  });

  final int? yearsOfExperience;
  final int? customersServed;
  final List<String> languages;
  final List<String> paymentMethods;
  final Map<String, dynamic> categorySpecificFields;

  static const Set<String> _handledKeys = {
    'business_name',
    'owner_name',
    'email',
    'service_radius',
    'service_area',
    'address',
    'landmark',
    'is_24x7_available',
    'working_days',
    'working_hours',
    'contact_numbers',
    'contact_number',
    'whatsapp_numbers',
    'whatsapp_number',
    'total_ev_slots',
    'available_ev_slots',
    'total_parking_slots',
    'available_parking_slots',
    'total_slots',
    'available_slots',
    'fuel_types',
    'station_amenities',
    'amenities',
    'station_highlights',
    'custom_amenities',
    'custom_station_highlights',
    'valid_commercial_towing_license',
    'fully_insured_transit_service',
    'live_support_24x7',
    'no_hidden_charges_guarantee',
    'government_registered_facility',
    'license_verified',
    'expert_staff_and_technicians',
    'free_pickup_service',
    'taxi_fleet_details',
    'popular_vehicles',
    'car_rental',
    'bike_rental',
    'available_vehicle_types',
    'available_car_types',
    'available_bike_types',
    'why_choose_us',
    'why_choose',
    'brands',
    'brands_supported',
    'supported_tyre_brands',
    'vehicles_supported',
    'supported_vehicle_types',
    'ambulance_types',
    'services_offered',
    'years_of_experience',
    'customers_served',
    'languages_known',
    'languages',
    'payment_methods',
    'jobs_completed',
    'pre_order_fuel_available',
    'vehicle_home_delivery_available',
  };

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      _buildBusinessInfoCard(categorySpecificFields),
      _buildCoverageCard(categorySpecificFields),
      _buildAvailabilityCard(categorySpecificFields),
      _buildContactInfoCard(categorySpecificFields),
      _buildCapacityCard(categorySpecificFields),
      _buildStationAmenitiesCard(categorySpecificFields),
      _buildTrustBadgesCard(categorySpecificFields),
      _buildFleetAndVehiclesCard(categorySpecificFields),
      _buildAdditionalDetailsCard(
        yearsOfExperience: yearsOfExperience,
        customersServed: customersServed,
        languages: languages,
        paymentMethods: paymentMethods,
        categorySpecificFields: categorySpecificFields,
      ),
    ].where((w) => w is! SizedBox).toList();

    if (cards.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: cards,
      ),
    );
  }

  // 1. Business Information Card
  static Widget _buildBusinessInfoCard(Map<String, dynamic> fields) {
    final businessName = _extractString(fields['business_name']);
    final ownerName = _extractString(fields['owner_name']);
    final email = _extractString(fields['email']);

    // Avoid displaying a redundant single-row card if only businessName is present,
    // as it is already the primary title displayed in ServiceInfoSection.
    if (ownerName == null && email == null) {
      return const SizedBox.shrink();
    }

    final rows = <Widget>[];
    if (businessName != null) {
      rows.add(_buildDetailRow(
        icon: Icons.storefront_outlined,
        label: 'Business Name',
        value: businessName,
      ));
    }
    if (ownerName != null) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.person_outline,
        label: 'Owner Name',
        value: ownerName,
      ));
    }
    if (email != null) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.email_outlined,
        label: 'Email',
        value: email,
      ));
    }

    return _buildCard(
      title: 'Business Information',
      icon: Icons.business_outlined,
      children: rows,
    );
  }

  // 2. Service Coverage & Location Card
  static Widget _buildCoverageCard(Map<String, dynamic> fields) {
    final serviceRadius = _extractString(fields['service_radius']);
    final serviceArea = _extractString(fields['service_area']);
    final address = _extractString(fields['address']);
    final landmark = _extractString(fields['landmark']);

    if (serviceRadius == null &&
        serviceArea == null &&
        address == null &&
        landmark == null) {
      return const SizedBox.shrink();
    }

    final rows = <Widget>[];
    if (serviceRadius != null) {
      rows.add(_buildDetailRow(
        icon: Icons.radar_outlined,
        label: 'Service Radius',
        value: serviceRadius.toLowerCase().contains('km') ||
                serviceRadius.toLowerCase().contains('radius')
            ? serviceRadius
            : '$serviceRadius km',
      ));
    }
    if (serviceArea != null && serviceArea != serviceRadius) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.map_outlined,
        label: 'Service Area',
        value: serviceArea,
      ));
    }
    if (address != null) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.location_on_outlined,
        label: 'Address',
        value: address,
      ));
    }
    if (landmark != null) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.navigation_outlined,
        label: 'Landmark',
        value: landmark,
      ));
    }

    return _buildCard(
      title: 'Service Coverage & Location',
      icon: Icons.place_outlined,
      children: rows,
    );
  }

  // 3. Availability & Working Hours Card
  static Widget _buildAvailabilityCard(Map<String, dynamic> fields) {
    final has24x7Key = fields.containsKey('is_24x7_available');
    final is24x7 = fields['is_24x7_available'] == true ||
        fields['is_24x7_available'] == 1 ||
        fields['is_24x7_available'] == '1' ||
        fields['is_24x7_available'] == 'true';
    final workingDays = _extractString(fields['working_days']);
    final workingHours = _extractString(fields['working_hours']);

    if (!has24x7Key && workingDays == null && workingHours == null) {
      return const SizedBox.shrink();
    }

    final rows = <Widget>[];
    if (has24x7Key) {
      rows.add(_buildDetailRow(
        icon: Icons.alarm_on_outlined,
        label: '24/7 Availability',
        value: is24x7 ? 'Available 24x7' : 'Not available',
      ));
    }
    if (workingDays != null) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.calendar_today_outlined,
        label: 'Working Days',
        value: workingDays,
      ));
    }
    if (workingHours != null) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.schedule_outlined,
        label: 'Working Hours',
        value: workingHours,
      ));
    }

    return _buildCard(
      title: 'Availability & Hours',
      icon: Icons.access_time_outlined,
      children: rows,
    );
  }

  // 4. Contact Information Card
  static Widget _buildContactInfoCard(Map<String, dynamic> fields) {
    final contactNumbers = _extractDeduplicatedList(
        fields['contact_numbers'], fields['contact_number']);
    final whatsappNumbers = _extractDeduplicatedList(
        fields['whatsapp_numbers'], fields['whatsapp_number']);

    if (contactNumbers.isEmpty && whatsappNumbers.isEmpty) {
      return const SizedBox.shrink();
    }

    final rows = <Widget>[];
    for (int i = 0; i < contactNumbers.length; i++) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.phone_outlined,
        label: contactNumbers.length > 1 ? 'Phone ${i + 1}' : 'Phone',
        value: contactNumbers[i],
      ));
    }
    for (int i = 0; i < whatsappNumbers.length; i++) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.chat_bubble_outline,
        label: whatsappNumbers.length > 1 ? 'WhatsApp ${i + 1}' : 'WhatsApp',
        value: whatsappNumbers[i],
      ));
    }

    return _buildCard(
      title: 'Contact Information',
      icon: Icons.phone_outlined,
      children: rows,
    );
  }

  // 5. Capacity & Slots Card (EV Charging & Parking)
  static Widget _buildCapacityCard(Map<String, dynamic> fields) {
    final totalSlots = fields['total_ev_slots'] ??
        fields['total_parking_slots'] ??
        fields['total_slots'];
    final availSlots = fields['available_ev_slots'] ??
        fields['available_parking_slots'] ??
        fields['available_slots'];

    if (totalSlots == null && availSlots == null) {
      return const SizedBox.shrink();
    }

    final rows = <Widget>[];
    if (totalSlots != null) {
      rows.add(_buildDetailRow(
        icon: Icons.local_parking_outlined,
        label: 'Total Slots',
        value: '$totalSlots Slots',
      ));
    }
    if (availSlots != null) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.check_circle_outline,
        label: 'Available Slots',
        value: '$availSlots Slots Available',
      ));
    }

    return _buildCard(
      title: 'Slot Capacity',
      icon: Icons.local_parking_outlined,
      children: rows,
    );
  }

  // 6. Station Amenities & Highlights Card
  static Widget _buildStationAmenitiesCard(Map<String, dynamic> fields) {
    final fuelTypes = _extractList(fields['fuel_types']);
    final rawAmenities = fields['station_amenities'] ?? fields['amenities'];
    final amenities = _extractList(rawAmenities);
    final highlights = _extractList(fields['station_highlights']);

    if (fuelTypes.isEmpty && amenities.isEmpty && highlights.isEmpty) {
      return const SizedBox.shrink();
    }

    final children = <Widget>[];
    if (fuelTypes.isNotEmpty) {
      children.add(_buildChipsGroup(label: 'Fuel Types Available', items: fuelTypes));
    }
    if (amenities.isNotEmpty) {
      if (children.isNotEmpty) children.add(const SizedBox(height: 12));
      children.add(_buildChipsGroup(label: 'Station Amenities', items: amenities));
    }
    if (highlights.isNotEmpty) {
      if (children.isNotEmpty) children.add(const SizedBox(height: 12));
      children.add(_buildChipsGroup(label: 'Station Highlights', items: highlights));
    }

    return _buildCard(
      title: 'Station Amenities & Features',
      icon: Icons.stars_outlined,
      children: children,
    );
  }

  // 7. Trust Badges & Guarantees Card (Towing & Scrap)
  static Widget _buildTrustBadgesCard(Map<String, dynamic> fields) {
    final hasCommercialLicense = fields.containsKey('valid_commercial_towing_license');
    final hasInsured = fields.containsKey('fully_insured_transit_service');
    final hasLiveSupport = fields.containsKey('live_support_24x7');
    final hasNoHiddenCharges = fields.containsKey('no_hidden_charges_guarantee');
    final hasGovRegistered = fields.containsKey('government_registered_facility');
    final hasLicenseVerified = fields.containsKey('license_verified');
    final hasExpertStaff = fields.containsKey('expert_staff_and_technicians');
    final hasFreePickup = fields.containsKey('free_pickup_service');

    if (!hasCommercialLicense &&
        !hasInsured &&
        !hasLiveSupport &&
        !hasNoHiddenCharges &&
        !hasGovRegistered &&
        !hasLicenseVerified &&
        !hasExpertStaff &&
        !hasFreePickup) {
      return const SizedBox.shrink();
    }

    final rows = <Widget>[];
    if (hasGovRegistered) {
      rows.add(_buildBadgeRow(
        label: 'Government Registered Facility',
        isVerified: fields['government_registered_facility'] == true,
      ));
    }
    if (hasCommercialLicense) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildBadgeRow(
        label: 'Commercial Towing License Verified',
        isVerified: fields['valid_commercial_towing_license'] == true,
      ));
    }
    if (hasLicenseVerified && !hasCommercialLicense) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildBadgeRow(
        label: 'Facility License Verified',
        isVerified: fields['license_verified'] == true,
      ));
    }
    if (hasInsured) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildBadgeRow(
        label: 'Fully Insured Transit Service',
        isVerified: fields['fully_insured_transit_service'] == true,
      ));
    }
    if (hasExpertStaff) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildBadgeRow(
        label: 'Expert Staff & Technicians',
        isVerified: fields['expert_staff_and_technicians'] == true,
      ));
    }
    if (hasFreePickup) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildBadgeRow(
        label: 'Free Pickup Service Available',
        isVerified: fields['free_pickup_service'] == true,
      ));
    }
    if (hasLiveSupport) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildBadgeRow(
        label: '24/7 Live Dispatch Support',
        isVerified: fields['live_support_24x7'] == true,
      ));
    }
    if (hasNoHiddenCharges) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildBadgeRow(
        label: 'No Hidden Charges Guarantee',
        isVerified: fields['no_hidden_charges_guarantee'] == true,
      ));
    }

    return _buildCard(
      title: 'Trust & Guarantees',
      icon: Icons.verified_user_outlined,
      children: rows,
    );
  }

  // 8. Fleet & Vehicles Card (Taxi, Rental, Marketplace)
  static Widget _buildFleetAndVehiclesCard(Map<String, dynamic> fields) {
    final taxiFleet = fields['taxi_fleet_details'];
    final popularVehicles = fields['popular_vehicles'];
    final carRental = fields['car_rental'];
    final bikeRental = fields['bike_rental'];

    final hasTaxi = taxiFleet is List && taxiFleet.isNotEmpty;
    final hasPopular = popularVehicles is List && popularVehicles.isNotEmpty;
    final hasCar = carRental is Map && carRental.isNotEmpty;
    final hasBike = bikeRental is Map && bikeRental.isNotEmpty;

    if (!hasTaxi && !hasPopular && !hasCar && !hasBike) {
      return const SizedBox.shrink();
    }

    final children = <Widget>[];
    if (hasTaxi) {
      children.add(_buildTaxiFleetSection(taxiFleet));
    }
    if (hasPopular) {
      if (children.isNotEmpty) children.add(const SizedBox(height: 12));
      children.add(_buildPopularVehiclesSection(popularVehicles));
    }
    if (hasCar) {
      if (children.isNotEmpty) children.add(const SizedBox(height: 12));
      children.add(_buildRentalSection(
        title: 'Car Rental',
        icon: Icons.directions_car_outlined,
        data: (carRental as Map).map((k, v) => MapEntry(k.toString(), v)),
      ));
    }
    if (hasBike) {
      if (children.isNotEmpty) children.add(const SizedBox(height: 12));
      children.add(_buildRentalSection(
        title: 'Bike Rental',
        icon: Icons.two_wheeler_outlined,
        data: (bikeRental as Map).map((k, v) => MapEntry(k.toString(), v)),
      ));
    }

    return _buildCard(
      title: 'Fleet & Vehicle Catalog',
      icon: Icons.directions_car_outlined,
      children: children,
    );
  }

  // 9. Additional Service Details Card
  static Widget _buildAdditionalDetailsCard({
    required int? yearsOfExperience,
    required int? customersServed,
    required List<String> languages,
    required List<String> paymentMethods,
    required Map<String, dynamic> categorySpecificFields,
  }) {
    final hasExperience = yearsOfExperience != null && yearsOfExperience > 0;
    final hasCustomers = customersServed != null && customersServed > 0;
    final hasLanguages = languages.isNotEmpty;
    final hasPayments = paymentMethods.isNotEmpty;

    final jobsCompleted = categorySpecificFields['jobs_completed'];
    final hasJobs = jobsCompleted != null &&
        (jobsCompleted is num && jobsCompleted > 0 ||
            jobsCompleted.toString().trim().isNotEmpty);

    final preOrderFuel = categorySpecificFields['pre_order_fuel_available'];
    final homeDelivery = categorySpecificFields['vehicle_home_delivery_available'];

    // Collect custom unhandled fields
    final customEntries = categorySpecificFields.entries
        .where((e) => !_handledKeys.contains(e.key) && _isValidValue(e.value))
        .toList();

    if (!hasExperience &&
        !hasCustomers &&
        !hasLanguages &&
        !hasPayments &&
        !hasJobs &&
        preOrderFuel == null &&
        homeDelivery == null &&
        customEntries.isEmpty) {
      return const SizedBox.shrink();
    }

    final rows = <Widget>[];
    if (hasExperience) {
      rows.add(_buildDetailRow(
        icon: Icons.workspace_premium_outlined,
        label: 'Experience',
        value: '$yearsOfExperience+ Years',
      ));
    }
    if (hasCustomers) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.people_outline,
        label: 'Customers Served',
        value: '$customersServed+ Customers',
      ));
    }
    if (hasLanguages) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.language_outlined,
        label: 'Languages Known',
        value: languages.join(', '),
      ));
    }
    if (hasPayments) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.payment_outlined,
        label: 'Payment Methods',
        value: paymentMethods.join(', '),
      ));
    }
    if (hasJobs) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.task_alt_outlined,
        label: 'Jobs Completed',
        value: '$jobsCompleted+ Jobs Completed',
      ));
    }
    if (preOrderFuel != null) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.local_gas_station_outlined,
        label: 'Pre-order Fuel Service',
        value: preOrderFuel == true ? 'Available' : 'Not available',
      ));
    }
    if (homeDelivery != null) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.delivery_dining_outlined,
        label: 'Home Delivery Available',
        value: homeDelivery == true ? 'Available' : 'Not available',
      ));
    }

    for (final entry in customEntries) {
      if (rows.isNotEmpty) rows.add(const Divider(color: Color(0xFFF1F5F9), height: 16));
      rows.add(_buildDetailRow(
        icon: Icons.info_outline,
        label: _formatKey(entry.key),
        value: _formatValue(entry.value),
      ));
    }

    return _buildCard(
      title: 'Service Details & Features',
      icon: Icons.info_outline,
      children: rows,
    );
  }

  // --- Reusable Widget Builders ---

  static Widget _buildCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTextStyles.caption(color: AppColors.textDarkBlue).copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  static Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 12.0,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.caption(color: AppColors.textPrimary).copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 12.0,
            ),
          ),
        ),
      ],
    );
  }

  static Widget _buildBadgeRow({
    required String label,
    required bool isVerified,
  }) {
    return Row(
      children: [
        Icon(
          isVerified ? Icons.check_circle : Icons.cancel_outlined,
          size: 16,
          color: isVerified ? AppColors.success : AppColors.textSecondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.caption(
              color: isVerified ? AppColors.textPrimary : AppColors.textSecondary,
            ).copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 12.0,
            ),
          ),
        ),
      ],
    );
  }

  static Widget _buildChipsGroup({
    required String label,
    required List<String> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 12.0,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((item) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                item,
                style: AppTextStyles.caption(color: AppColors.textDarkBlue).copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 11.5,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  static Widget _buildRentalSection({
    required String title,
    required IconData icon,
    required Map<String, dynamic> data,
  }) {
    final types = data['available_car_types'] ?? data['available_bike_types'];
    final whyChoose = data['why_choose_us'];
    final homeDelivery = data['vehicle_home_delivery_available'];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 2.0, bottom: 2.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTextStyles.caption(color: AppColors.textDarkBlue).copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isValidValue(types)) ...[
            _buildSubDetailRow(
              label: title == 'Car Rental' ? 'Available Car Types' : 'Available Bike Types',
              value: _formatValue(types),
            ),
            const SizedBox(height: 6),
          ],
          if (_isValidValue(whyChoose)) ...[
            _buildSubDetailRow(
              label: 'Why Choose Us',
              value: _formatValue(whyChoose),
            ),
            const SizedBox(height: 6),
          ],
          if (homeDelivery != null) ...[
            _buildSubDetailRow(
              label: 'Home Delivery',
              value: (homeDelivery == true || homeDelivery.toString().toLowerCase() == 'true')
                  ? 'Available'
                  : 'Not Available',
            ),
          ],
        ],
      ),
    );
  }

  static Widget _buildTaxiFleetSection(List vehicles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.local_taxi_outlined, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              'Taxi Fleet Details (${vehicles.length})',
              style: AppTextStyles.caption(color: AppColors.textDarkBlue).copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 13.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final v in vehicles)
          if (v is Map)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 6.0),
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isValidValue(v['model_name']))
                    _buildSubDetailRow(label: 'Model Name', value: v['model_name'].toString()),
                  if (_isValidValue(v['registration_number'])) ...[
                    const SizedBox(height: 4),
                    _buildSubDetailRow(
                        label: 'Registration Number', value: v['registration_number'].toString()),
                  ],
                  if (_isValidValue(v['vehicle_category'])) ...[
                    const SizedBox(height: 4),
                    _buildSubDetailRow(
                        label: 'Vehicle Category', value: v['vehicle_category'].toString()),
                  ],
                  if (_isValidValue(v['seating_capacity'])) ...[
                    const SizedBox(height: 4),
                    _buildSubDetailRow(
                        label: 'Seating Capacity', value: '${v['seating_capacity']} Seats'),
                  ],
                ],
              ),
            ),
      ],
    );
  }

  static Widget _buildPopularVehiclesSection(List vehicles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.directions_car_filled_outlined, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              'Popular Vehicles (${vehicles.length})',
              style: AppTextStyles.caption(color: AppColors.textDarkBlue).copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 13.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final v in vehicles)
          if (v is Map)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 6.0),
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isValidValue(v['model_name']))
                    _buildSubDetailRow(label: 'Model Name', value: v['model_name'].toString()),
                  if (_isValidValue(v['body_type'])) ...[
                    const SizedBox(height: 4),
                    _buildSubDetailRow(label: 'Body Type', value: v['body_type'].toString()),
                  ],
                  if (_isValidValue(v['fuel_type'])) ...[
                    const SizedBox(height: 4),
                    _buildSubDetailRow(label: 'Fuel Type', value: v['fuel_type'].toString()),
                  ],
                ],
              ),
            )
          else if (_isValidValue(v))
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 6.0),
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                v.toString(),
                style: AppTextStyles.caption(color: AppColors.textPrimary).copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 12.0,
                ),
              ),
            ),
      ],
    );
  }

  static Widget _buildSubDetailRow({required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 12.0,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.caption(color: AppColors.textPrimary).copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 12.0,
            ),
          ),
        ),
      ],
    );
  }

  // --- Helper Methods ---

  static String? _extractString(dynamic val) {
    if (val == null) return null;
    final str = val.toString().trim();
    if (str.isEmpty ||
        str.toLowerCase() == 'null' ||
        str == '[]' ||
        str == '{}') {
      return null;
    }
    return str;
  }

  static List<String> _extractList(dynamic val) {
    if (val == null) return const [];
    if (val is List) {
      return val
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty && e.toLowerCase() != 'null')
          .toList();
    }
    return const [];
  }

  static List<String> _extractDeduplicatedList(dynamic listVal, dynamic singleVal) {
    final list = _extractList(listVal);
    final single = _extractString(singleVal);
    final result = <String>[];
    for (final item in list) {
      if (!result.contains(item)) result.add(item);
    }
    if (single != null && !result.contains(single)) {
      result.add(single);
    }
    return result;
  }

  static bool _isValidValue(dynamic val) {
    if (val == null) return false;
    if (val is String &&
        (val.trim().isEmpty ||
            val.trim().toLowerCase() == 'null' ||
            val.trim() == '[]' ||
            val.trim() == '{}')) {
      return false;
    }
    if (val is List && val.isEmpty) return false;
    if (val is Map && val.isEmpty) return false;
    if (val is bool) return true;
    return true;
  }

  static String _formatKey(String raw) {
    return raw
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? '' : w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }

  static String _formatValue(dynamic val) {
    if (val is List) {
      return val.map((e) => _formatValue(e)).join(', ');
    }
    if (val is bool) {
      return val ? 'Available' : 'Not available';
    }
    if (val is Map) {
      return val.entries
          .map((e) => '${_formatKey(e.key.toString())}: ${_formatValue(e.value)}')
          .join('; ');
    }
    return val.toString();
  }
}
