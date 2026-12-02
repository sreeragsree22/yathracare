import 'package:flutter/material.dart';

/// Workshop-specific presentation section for the Business Details screen.
///
/// Note: Workshop currently uses common presentation sections:
/// - [CoreBusinessFieldsSection]
/// - [SupportedVehicleTypesSection]
/// - [BrandsSelectionSection]
/// - [AboutSection]
/// - Years of experience & Customers Served metrics
/// - [PaymentMethodsSection]
/// - [CoreBusinessContactSection]
///
/// This component provides the dedicated architectural slot for any
/// future Workshop-specific fields (e.g. Estimated Time, bay count, specialized equipment).
class WorkshopSection extends StatelessWidget {
  const WorkshopSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
