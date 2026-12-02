import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

class ProviderSosScreen extends StatefulWidget {
  const ProviderSosScreen({super.key});

  @override
  State<ProviderSosScreen> createState() => _ProviderSosScreenState();
}

class _ProviderSosScreenState extends State<ProviderSosScreen> {
  final List<Map<String, String>> _emergencyContacts = [
    {
      'name': 'Emergency Contact 1',
      'phone': '+91 98765 43210',
      'relation': 'Primary'
    },
    {
      'name': 'Service Operations Head',
      'phone': '+91 98765 43211',
      'relation': 'Operations'
    },
  ];

  void _showEmergencyServicesDialog() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: AppColors.sosRed.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_amber_rounded,
                      color: AppColors.sosRed, size: 24.0),
                ),
                const SizedBox(width: 12.0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency Services',
                      style: AppTextStyles.headingSmall(
                              color: AppColors.textPrimary)
                          .copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Select a service to connect immediately',
                      style:
                          AppTextStyles.caption(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20.0),
            _buildServiceDialTile(
              title: 'Police Helpline',
              number: '100',
              subtitle: 'State Police Emergency',
              color: const Color(0xFF1E88E5),
              icon: Icons.local_police_outlined,
            ),
            const SizedBox(height: 10.0),
            _buildServiceDialTile(
              title: 'Ambulance Service',
              number: '108',
              subtitle: 'Medical Emergency & Rescue',
              color: AppColors.sosRed,
              icon: Icons.medical_services_outlined,
            ),
            const SizedBox(height: 10.0),
            _buildServiceDialTile(
              title: 'Fire Force',
              number: '101',
              subtitle: 'Fire & Disaster Rescue',
              color: const Color(0xFFE65100),
              icon: Icons.local_fire_department_outlined,
            ),
            const SizedBox(height: 10.0),
            _buildServiceDialTile(
              title: 'National Emergency',
              number: '112',
              subtitle: 'All-in-One Helpline',
              color: const Color(0xFF2E7D32),
              icon: Icons.emergency_outlined,
            ),
            const SizedBox(height: 12.0),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceDialTile({
    required String title,
    required String number,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dialing $title ($number)...'),
            backgroundColor: color,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      borderRadius: BorderRadius.circular(14.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: color.withAlpha(50), width: 1.0),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style:
                        AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                            .copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style:
                        AppTextStyles.caption(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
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
                        fontSize: 12.0,
                        fontWeight: FontWeight.w800,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddContactSheet() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final relationCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Emergency Contact',
              style: AppTextStyles.headingSmall(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6.0),
            Text(
              'Save a contact to quickly reach during emergencies.',
              style: AppTextStyles.caption(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Contact Name',
                hintText: 'e.g. Operations Manager',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12.0),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: '+91 98765 43210',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12.0),
            TextField(
              controller: relationCtrl,
              decoration: const InputDecoration(
                labelText: 'Role / Relationship (Optional)',
                hintText: 'e.g. Manager, Supervisor',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20.0),
            SizedBox(
              width: double.infinity,
              height: 48.0,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sosRed,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  if (nameCtrl.text.trim().isNotEmpty &&
                      phoneCtrl.text.trim().isNotEmpty) {
                    setState(() {
                      _emergencyContacts.add({
                        'name': nameCtrl.text.trim(),
                        'phone': phoneCtrl.text.trim(),
                        'relation': relationCtrl.text.trim(),
                      });
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Emergency contact added successfully!')),
                    );
                  }
                },
                child: const Text('Save Contact',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              'Emergency SOS',
              style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                  .copyWith(
                fontSize: 16.0,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              'Get immediate help and connect with Yatra Care Admin',
              style: AppTextStyles.caption(color: AppColors.textSecondary)
                  .copyWith(
                fontSize: 10.5,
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
              // 1. Emergency SOS Red Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.sosRed,
                      Color(0xFFC61A25),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3DF43F5E),
                      blurRadius: 16.0,
                      offset: Offset(0, 6),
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
                            color: Colors.white.withAlpha(50),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.emergency_share_rounded,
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
                                'Contact emergency services quickly.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18.0),
                    SizedBox(
                      width: double.infinity,
                      height: 48.0,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.sosRed,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        onPressed: _showEmergencyServicesDialog,
                        icon: const Icon(Icons.call_rounded,
                            size: 20.0, color: AppColors.sosRed),
                        label: const Text(
                          'Call Emergency Services',
                          style: TextStyle(
                            fontSize: 14.0,
                            fontWeight: FontWeight.w800,
                            color: AppColors.sosRed,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16.0),

              // 2. Dedicated Connect to Yatra Care Admin Support Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18.0),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: const Color(0xFFBAE6FD)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 8.0,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10.0),
                          decoration: const BoxDecoration(
                            color: Color(0xFFE0F2FE),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.support_agent_rounded,
                              color: Color(0xFF0284C7), size: 24.0),
                        ),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Connect with Yatra Care Admin',
                                style: AppTextStyles.bodyMedium(
                                        color: AppColors.textPrimary)
                                    .copyWith(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Direct 24/7 dedicated helpline for service providers',
                                style: AppTextStyles.caption(
                                    color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14.0),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Admin Hotline',
                                  style: AppTextStyles.caption(
                                      color: AppColors.textSecondary)),
                              Text('+91 1800 123 4567',
                                  style: AppTextStyles.bodyMedium(
                                          color: AppColors.primary)
                                      .copyWith(fontWeight: FontWeight.w700)),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Connecting to Yatra Care Admin Hotline: +91 1800 123 4567...'),
                                  backgroundColor: AppColors.primary,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                            icon: const Icon(Icons.phone,
                                size: 14, color: Colors.white),
                            label: const Text('Call Admin',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 4. Emergency Contacts
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Emergency Contacts',
                    style:
                        AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                            .copyWith(fontWeight: FontWeight.w700),
                  ),
                  TextButton.icon(
                    onPressed: _showAddContactSheet,
                    icon: const Icon(Icons.add,
                        size: 16, color: AppColors.primary),
                    label: const Text('Add Contact',
                        style:
                            TextStyle(color: AppColors.primary, fontSize: 11)),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              for (final contact in _emergencyContacts) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 8.0),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14.0, vertical: 12.0),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person,
                            color: AppColors.primary, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(contact['name'] ?? '',
                                style: AppTextStyles.bodyMedium(
                                        color: AppColors.textPrimary)
                                    .copyWith(fontWeight: FontWeight.w600)),
                            Text(contact['phone'] ?? '',
                                style: AppTextStyles.caption(
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.phone_outlined,
                            color: AppColors.primary, size: 20),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    'Calling ${contact['name']} (${contact['phone']})...')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
