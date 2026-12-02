import 'package:flutter/material.dart';

/// Vehicle Detailing-specific presentation section for the Business Details screen.
///
/// Note: Vehicle Detailing currently uses common presentation sections:
/// - [CoreBusinessFieldsSection]
/// - [SupportedVehicleTypesSection]
/// - [BrandsSelectionSection]
/// - [AboutSection] (required)
/// - Years of experience metric (required)
/// - [LanguageSelectorWidget]
/// - [CoreBusinessContactSection] (required)
///
/// This component provides the dedicated architectural boundary for any
/// future Vehicle Detailing-specific fields (e.g. ceramic coating packages, detailing bay count).
class VehicleDetailingSection extends StatelessWidget {
  const VehicleDetailingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
