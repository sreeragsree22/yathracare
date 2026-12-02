import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/service_details/data/models/service_details_model.dart';

/// Dedicated presentation widget rendering the 5 organized sections for Ambulance Service Details:
/// 1. Business Information (Business name, Owner name, Email)
/// 2. Ambulance Services (Ambulance types, Services offered)
/// 3. Service Coverage (Service radius/area, Branch address, Landmark)
/// 4. Availability (24/7 availability - true/false clearly indicated, Working days, Working hours)
/// 5. Contact Information (Deduplicated contact numbers, WhatsApp numbers)
class AmbulanceServiceDetailsSection extends StatelessWidget {
  const AmbulanceServiceDetailsSection({
    super.key,
    required this.details,
  });

  final ServiceDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final fields = details.categorySpecificFields;

    // 1. Business Information fields
    final businessName = _extractString(fields['business_name']) ??
        (details.serviceName.trim().isNotEmpty ? details.serviceName.trim() : null);
    final ownerName = _extractString(fields['owner_name']);
    final email = _extractString(fields['email']);
    final hasBusinessInfo = businessName != null || ownerName != null || email != null;

    // 2. Ambulance Services fields
    final ambulanceTypes = _extractList(fields['ambulance_types']);
    final servicesOffered = _extractList(fields['services_offered']).isNotEmpty
        ? _extractList(fields['services_offered'])
        : details.servicesOffered.map((s) => s.title).toList();
    final hasAmbulanceServices =
        ambulanceTypes.isNotEmpty || servicesOffered.isNotEmpty;

    // 3. Service Coverage fields
    final serviceRadius = _extractString(fields['service_radius']) ??
        _extractString(fields['service_area']);
    final address = _extractString(fields['address']) ??
        (details.locationText.trim().isNotEmpty ? details.locationText.trim() : null);
    final landmark = _extractString(fields['landmark']);
    final hasCoverage =
        serviceRadius != null || address != null || landmark != null;

    // 4. Availability fields
    final has24x7Key = fields.containsKey('is_24x7_available');
    final is24x7 = fields['is_24x7_available'] == true ||
        fields['is_24x7_available'] == 1 ||
        fields['is_24x7_available'] == '1' ||
        fields['is_24x7_available'] == 'true';
    final workingDays = _extractString(fields['working_days']);
    final workingHours = _extractString(fields['working_hours']);
    final hasAvailability = has24x7Key || workingDays != null || workingHours != null;

    // 5. Contact Information fields (Deduplicated)
    final contactNumbers = _extractDeduplicatedList(fields['contact_numbers'], fields['contact_number']);
    final whatsappNumbers = _extractDeduplicatedList(fields['whatsapp_numbers'], fields['whatsapp_number']);
    final hasContactInfo = contactNumbers.isNotEmpty || whatsappNumbers.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section 1: Business Information
          if (hasBusinessInfo) ...[
            _buildCard(
              title: 'Business Information',
              icon: Icons.business_outlined,
              children: [
                if (businessName != null)
                  _buildDetailRow(
                    icon: Icons.storefront_outlined,
                    label: 'Business Name',
                    value: businessName,
                  ),
                if (ownerName != null) ...[
                  if (businessName != null) const Divider(color: Color(0xFFF1F5F9), height: 16),
                  _buildDetailRow(
                    icon: Icons.person_outline,
                    label: 'Owner Name',
                    value: ownerName,
                  ),
                ],
                if (email != null) ...[
                  if (businessName != null || ownerName != null)
                    const Divider(color: Color(0xFFF1F5F9), height: 16),
                  _buildDetailRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: email,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Section 2: Ambulance Services
          if (hasAmbulanceServices) ...[
            _buildCard(
              title: 'Ambulance Services',
              icon: Icons.medical_services_outlined,
              children: [
                if (ambulanceTypes.isNotEmpty) ...[
                  Text(
                    'Ambulance Types',
                    style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ambulanceTypes.map((type) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.emergency_outlined,
                                size: 14, color: AppColors.primary),
                            const SizedBox(width: 6),
                            Text(
                              type,
                              style: AppTextStyles.caption(color: AppColors.textPrimary).copyWith(
                                fontWeight: FontWeight.w500,
                                fontSize: 12.0,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
                if (servicesOffered.isNotEmpty) ...[
                  if (ambulanceTypes.isNotEmpty)
                    const Divider(color: Color(0xFFF1F5F9), height: 20),
                  Text(
                    'Services Offered',
                    style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: servicesOffered.map((svc) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_outline,
                                size: 14, color: Color(0xFF166534)),
                            const SizedBox(width: 6),
                            Text(
                              svc,
                              style: AppTextStyles.caption(color: AppColors.textPrimary).copyWith(
                                fontWeight: FontWeight.w500,
                                fontSize: 12.0,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Section 3: Service Coverage
          if (hasCoverage) ...[
            _buildCard(
              title: 'Service Coverage',
              icon: Icons.near_me_outlined,
              children: [
                if (serviceRadius != null)
                  _buildDetailRow(
                    icon: Icons.radar_outlined,
                    label: 'Service Radius',
                    value: serviceRadius,
                  ),
                if (address != null) ...[
                  if (serviceRadius != null)
                    const Divider(color: Color(0xFFF1F5F9), height: 16),
                  _buildDetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Branch Address',
                    value: address,
                  ),
                ],
                if (landmark != null) ...[
                  if (serviceRadius != null || address != null)
                    const Divider(color: Color(0xFFF1F5F9), height: 16),
                  _buildDetailRow(
                    icon: Icons.flag_outlined,
                    label: 'Landmark',
                    value: landmark,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Section 4: Availability
          if (hasAvailability) ...[
            _buildCard(
              title: 'Availability',
              icon: Icons.access_time_outlined,
              children: [
                if (has24x7Key)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.all_inclusive_outlined,
                              size: 16, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            '24/7 Availability:',
                            style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 12.0,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: is24x7 ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: is24x7 ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              is24x7 ? Icons.check_circle_rounded : Icons.cancel_outlined,
                              size: 13,
                              color: is24x7 ? const Color(0xFF166534) : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              is24x7 ? 'Available' : 'Not available',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: is24x7 ? const Color(0xFF166534) : const Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                if (workingDays != null) ...[
                  if (has24x7Key) const Divider(color: Color(0xFFF1F5F9), height: 16),
                  _buildDetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Working Days',
                    value: workingDays,
                  ),
                ],
                if (workingHours != null) ...[
                  if (has24x7Key || workingDays != null)
                    const Divider(color: Color(0xFFF1F5F9), height: 16),
                  _buildDetailRow(
                    icon: Icons.schedule_outlined,
                    label: 'Working Hours',
                    value: workingHours,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Section 5: Contact Information
          if (hasContactInfo) ...[
            _buildCard(
              title: 'Contact Information',
              icon: Icons.contact_phone_outlined,
              children: [
                if (contactNumbers.isNotEmpty) ...[
                  Text(
                    contactNumbers.length > 1 ? 'Contact Numbers' : 'Contact Number',
                    style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final num in contactNumbers)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3.0),
                      child: Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 15, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            num,
                            style: AppTextStyles.caption(color: AppColors.textPrimary).copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 13.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                if (whatsappNumbers.isNotEmpty) ...[
                  if (contactNumbers.isNotEmpty)
                    const Divider(color: Color(0xFFF1F5F9), height: 16),
                  Text(
                    whatsappNumbers.length > 1 ? 'WhatsApp Numbers' : 'WhatsApp Number',
                    style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final num in whatsappNumbers)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3.0),
                      child: Row(
                        children: [
                          const Icon(Icons.chat_outlined, size: 15, color: Color(0xFF16A34A)),
                          const SizedBox(width: 8),
                          Text(
                            num,
                            style: AppTextStyles.caption(color: AppColors.textPrimary).copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 13.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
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
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: AppTextStyles.headingSmall(color: AppColors.textDarkBlue).copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow({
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
          '$label: ',
          style: AppTextStyles.caption(color: AppColors.textSecondary).copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 12.0,
          ),
        ),
        const SizedBox(width: 4),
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

  static String? _extractString(dynamic val) {
    if (val == null) return null;
    final s = val.toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null' || s == '[]' || s == '{}') {
      return null;
    }
    return s;
  }

  static List<String> _extractList(dynamic val) {
    if (val == null) return const [];
    final List<String> result = [];
    if (val is List) {
      for (final item in val) {
        if (item != null) {
          final s = item.toString().trim();
          if (s.isNotEmpty && !result.contains(s)) result.add(s);
        }
      }
    } else if (val is String && val.trim().isNotEmpty) {
      result.add(val.trim());
    }
    return result;
  }

  static List<String> _extractDeduplicatedList(dynamic listVal, dynamic singleVal) {
    final List<String> result = [];
    if (listVal is List) {
      for (final item in listVal) {
        if (item != null) {
          final s = item.toString().trim();
          if (s.isNotEmpty && !result.contains(s)) result.add(s);
        }
      }
    }
    if (singleVal != null) {
      final s = singleVal.toString().trim();
      if (s.isNotEmpty && !result.contains(s)) result.add(s);
    }
    return result;
  }
}
