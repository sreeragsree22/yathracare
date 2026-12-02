import 'package:flutter/material.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_type_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/business_type_card.dart';

class BusinessTypeGrid extends StatelessWidget {
  const BusinessTypeGrid({
    super.key,
    required this.items,
    required this.selectedIds,
    required this.onToggle,
    this.disabledIds = const {},
    this.onDisabledTap,
  });

  final List<BusinessTypeModel> items;
  final Set<String> selectedIds;
  final ValueChanged<String> onToggle;
  final Set<String> disabledIds;
  final ValueChanged<String>? onDisabledTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isTablet = constraints.maxWidth > 600;
        final int crossAxisCount = isTablet ? 3 : 2;
        final double childAspectRatio = isTablet ? 1.25 : 1.10;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            final bool isSelected = selectedIds.contains(item.id);
            final bool isAlreadyAdded = disabledIds.contains(item.id);

            return BusinessTypeCard(
              item: item,
              isSelected: isSelected,
              isAlreadyAdded: isAlreadyAdded,
              onTap: () => onToggle(item.id),
              onDisabledTap: () => onDisabledTap?.call(item.id),
            );
          },
        );
      },
    );
  }
}
