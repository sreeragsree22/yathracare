import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';

import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';

class ServiceNavigationTabsBar extends ConsumerStatefulWidget {
  const ServiceNavigationTabsBar({
    super.key,
    required this.selectedCategoryIds,
    required this.activeCategoryId,
    required this.onTabSelected,
    this.completionStatusMap = const {},
    this.showCompletionIcons = true,
  });

  final Set<String> selectedCategoryIds;
  final String activeCategoryId;
  final ValueChanged<String> onTabSelected;
  final Map<String, bool> completionStatusMap;
  final bool showCompletionIcons;

  @override
  ConsumerState<ServiceNavigationTabsBar> createState() =>
      _ServiceNavigationTabsBarState();
}

class _ServiceNavigationTabsBarState
    extends ConsumerState<ServiceNavigationTabsBar> {
  final Map<String, GlobalKey> _tabKeys = {};

  @override
  void initState() {
    super.initState();
    _scrollToActiveTab();
  }

  @override
  void didUpdateWidget(covariant ServiceNavigationTabsBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final activeList = widget.selectedCategoryIds
        .where((id) => !ServiceIdentifiers.isMechanic(id))
        .toSet()
        .toList();
    final validKeys = activeList
        .asMap()
        .entries
        .map((e) => 'service_tab_${e.value}_${e.key}')
        .toSet();
    _tabKeys.removeWhere((k, _) => !validKeys.contains(k));
    if (oldWidget.activeCategoryId != widget.activeCategoryId) {
      _scrollToActiveTab();
    }
  }

  @override
  void dispose() {
    _tabKeys.clear();
    super.dispose();
  }

  void _scrollToActiveTab() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final activeList = widget.selectedCategoryIds
          .where((id) => !ServiceIdentifiers.isMechanic(id))
          .toSet()
          .toList();
      final activeIndex = activeList.indexOf(widget.activeCategoryId);
      if (activeIndex != -1) {
        final tabKey = 'service_tab_${widget.activeCategoryId}_$activeIndex';
        final key = _tabKeys[tabKey];
        if (key?.currentContext != null) {
          final renderObject = key!.currentContext!.findRenderObject();
          if (renderObject is RenderBox && renderObject.hasSize) {
            Scrollable.ensureVisible(
              key.currentContext!,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              alignment: 0.5,
            );
          }
        }
      }
    });
  }

  String _getCategoryTitle(String id) =>
      ServiceIdentifiers.getTabDisplayName(id);

  @override
  Widget build(BuildContext context) {
    final activeList = widget.selectedCategoryIds
        .where((id) => !ServiceIdentifiers.isMechanic(id))
        .toList();
    if (activeList.isEmpty) {
      activeList.add(ServiceIdentifiers.workshop);
    }

    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (int i = 0; i < activeList.length; i++) ...[
                  () {
                    final catId = activeList[i];
                    final tabKey = 'service_tab_${catId}_$i';
                    return _buildTabChip(
                      key: _tabKeys.putIfAbsent(
                          tabKey, () => GlobalKey(debugLabel: tabKey)),
                      context: context,
                      catId: catId,
                      title: _getCategoryTitle(catId),
                      isActive: catId == widget.activeCategoryId,
                      isComplete: widget.showCompletionIcons &&
                          (widget.completionStatusMap[catId] ?? false),
                    );
                  }(),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabChip({
    Key? key,
    required BuildContext context,
    required String catId,
    required String title,
    required bool isActive,
    required bool isComplete,
  }) {
    return GestureDetector(
      key: key,
      onTap: () {
        widget.onTabSelected(catId);
        _scrollToActiveTab();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.inputBorder,
            width: isActive ? 1.5 : 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(50),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppTextStyles.bodyMedium(
                color: isActive ? AppColors.textWhite : AppColors.textPrimary,
              ).copyWith(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (isComplete) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? AppColors.textWhite.withAlpha(40)
                      : AppColors.success.withAlpha(25),
                ),
                child: Icon(
                  Icons.check,
                  size: 11,
                  color: isActive ? AppColors.textWhite : AppColors.success,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
