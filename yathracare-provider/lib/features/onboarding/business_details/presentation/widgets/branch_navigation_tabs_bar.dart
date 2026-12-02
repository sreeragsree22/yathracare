import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';

/// Horizontal navigation tab bar for managing and switching between branches.
///
/// Displayed as Row 2 immediately underneath the service categories tabs bar.
class BranchNavigationTabsBar extends StatefulWidget {
  const BranchNavigationTabsBar({
    super.key,
    required this.branches,
    required this.activeBranchId,
    required this.activeCategoryId,
    required this.onBranchSelected,
    required this.onAddBranch,
    this.onRenameBranch,
    this.onDeleteBranch,
    this.onSetPrimaryBranch,
    this.branchDisplayName,
    this.isAddBranchEnabled = true,
    this.onAddBranchDisabled,
    this.onBlockedBranchTap,
    this.allowDirectTabSwitching = false,
  });

  final List<BranchModel> branches;
  final String activeBranchId;
  final String activeCategoryId;
  final ValueChanged<String> onBranchSelected;
  final VoidCallback onAddBranch;
  final void Function(String branchId, String newName)? onRenameBranch;
  final void Function(String branchId)? onDeleteBranch;
  final void Function(String branchId)? onSetPrimaryBranch;
  final String Function(BranchModel branch)? branchDisplayName;
  final bool isAddBranchEnabled;
  final VoidCallback? onAddBranchDisabled;
  final void Function(BranchModel branch)? onBlockedBranchTap;
  final bool allowDirectTabSwitching;

  @override
  State<BranchNavigationTabsBar> createState() =>
      _BranchNavigationTabsBarState();
}

class _BranchNavigationTabsBarState extends State<BranchNavigationTabsBar> {
  final Map<String, GlobalKey> _tabKeys = {};

  @override
  void didUpdateWidget(covariant BranchNavigationTabsBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final validKeys = widget.branches
        .asMap()
        .entries
        .map((e) => 'branch_tab_${e.value.id}_${e.key}')
        .toSet();
    _tabKeys.removeWhere((k, _) => !validKeys.contains(k));
    if (oldWidget.activeBranchId != widget.activeBranchId) {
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
      final activeIndex =
          widget.branches.indexWhere((b) => b.id == widget.activeBranchId);
      if (activeIndex != -1) {
        final tabKey = 'branch_tab_${widget.activeBranchId}_$activeIndex';
        final key = _tabKeys[tabKey];
        if (key?.currentContext != null) {
          Scrollable.ensureVisible(
            key!.currentContext!,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOutCubic,
            alignment: 0.5,
          );
        }
      }
    });
  }

  void _showBranchActionsMenu(BuildContext context, BranchModel branch) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        branch.isPrimary
                            ? Icons.home_work_outlined
                            : Icons.storefront_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          branch.name,
                          style: AppTextStyles.headingSmall(
                            color: AppColors.textPrimary,
                          ).copyWith(fontSize: 14),
                        ),
                      ),
                      if (branch.isPrimary)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'PRIMARY',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.edit_outlined, size: 20),
                  title: const Text('Rename Branch'),
                  onTap: () {
                    Navigator.of(bottomSheetContext).pop();
                    _showRenameDialog(context, branch);
                  },
                ),
                if (!branch.isPrimary)
                  ListTile(
                    leading: const Icon(Icons.star_outline_rounded,
                        color: AppColors.primary, size: 20),
                    title: const Text('Set as Primary Branch (HQ)'),
                    onTap: () {
                      Navigator.of(bottomSheetContext).pop();
                      if (widget.onSetPrimaryBranch != null) {
                        widget.onSetPrimaryBranch!(branch.id);
                      }
                    },
                  ),
                if (widget.branches.length > 1)
                  ListTile(
                    leading: const Icon(Icons.delete_outline,
                        color: AppColors.error, size: 20),
                    title: const Text(
                      'Delete Branch',
                      style: TextStyle(color: AppColors.error),
                    ),
                    onTap: () {
                      Navigator.of(bottomSheetContext).pop();
                      _confirmDeleteBranch(context, branch);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRenameDialog(BuildContext context, BranchModel branch) {
    final controller = TextEditingController(text: branch.name);
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Rename Branch',
            style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                .copyWith(fontSize: 15),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: AppTextStyles.bodyMedium(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Enter branch name',
              hintStyle: AppTextStyles.inputHint(color: AppColors.textHint),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final newName = controller.text.trim();
                if (newName.isNotEmpty && widget.onRenameBranch != null) {
                  widget.onRenameBranch!(branch.id, newName);
                }
                Navigator.of(dialogCtx).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteBranch(BuildContext context, BranchModel branch) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Delete ${branch.name}?',
            style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                .copyWith(fontSize: 15),
          ),
          content: Text(
            'Are you sure you want to delete this branch? All configurations, photos, and documents for this branch will be removed.',
            style: AppTextStyles.bodySmall(color: AppColors.textSecondary)
                .copyWith(fontSize: 12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (widget.onDeleteBranch != null) {
                  widget.onDeleteBranch!(branch.id);
                }
                Navigator.of(dialogCtx).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF1F5FC),
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.alt_route_rounded,
                size: 13,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                'BRANCHES',
                style: AppTextStyles.caption(color: AppColors.textSecondary)
                    .copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${widget.branches.length}',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (int i = 0; i < widget.branches.length; i++) ...[
                  () {
                    final branch = widget.branches[i];
                    final tabKey = 'branch_tab_${branch.id}_$i';
                    return _buildBranchChip(
                      key: _tabKeys.putIfAbsent(
                          tabKey, () => GlobalKey(debugLabel: tabKey)),
                      context: context,
                      branch: branch,
                      isActive: branch.id == widget.activeBranchId,
                      offersActiveCategory: branch.isPrimary ||
                          branch.enabledServiceCategoryIds
                              .contains(widget.activeCategoryId),
                    );
                  }(),
                  const SizedBox(width: 8),
                ],
                _buildAddBranchChip(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchChip({
    Key? key,
    required BuildContext context,
    required BranchModel branch,
    required bool isActive,
    required bool offersActiveCategory,
  }) {
    return GestureDetector(
      key: key,
      onTap: () {
        if (isActive) return;
        if (!widget.allowDirectTabSwitching &&
            widget.onBlockedBranchTap != null) {
          widget.onBlockedBranchTap!(branch);
          return;
        }
        widget.onBranchSelected(branch.id);
        _scrollToActiveTab();
      },
      onLongPress: () => _showBranchActionsMenu(context, branch),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1E293B) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? const Color(0xFF0F172A) : AppColors.inputBorder,
            width: isActive ? 1.4 : 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(35),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              branch.isPrimary
                  ? Icons.home_work_outlined
                  : Icons.storefront_outlined,
              size: 13,
              color: isActive ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 6),
            () {
              final customLabel = widget.branchDisplayName?.call(branch);
              final label =
                  (customLabel != null && customLabel.trim().isNotEmpty)
                      ? customLabel.trim()
                      : branch.name;
              return Text(
                label,
                style: AppTextStyles.bodyMedium(
                  color: isActive ? Colors.white : AppColors.textPrimary,
                ).copyWith(
                  fontSize: 11.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                ),
              );
            }(),
            if (branch.isPrimary) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.white.withAlpha(40)
                      : AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  'HQ',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: isActive ? Colors.white : AppColors.primary,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 6),
            // Service category offering dot indicator
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: offersActiveCategory
                    ? (isActive ? const Color(0xFF4ADE80) : AppColors.success)
                    : (isActive ? Colors.white38 : AppColors.textHint),
              ),
            ),
            // Menu trigger for options
            const SizedBox(width: 4),
            InkWell(
              onTap: () => _showBranchActionsMenu(context, branch),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  Icons.more_vert,
                  size: 13,
                  color: isActive ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddBranchChip(BuildContext context) {
    final bool isEnabled = widget.isAddBranchEnabled;
    return GestureDetector(
      onTap: () {
        if (!isEnabled) {
          if (widget.onAddBranchDisabled != null) {
            widget.onAddBranchDisabled!();
          }
          return;
        }
        widget.onAddBranch();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isEnabled ? AppColors.surface : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isEnabled ? AppColors.primary : const Color(0xFFCBD5E1),
            width: 1.2,
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isEnabled ? Icons.add_circle_outline : Icons.lock_outline,
              size: 13,
              color: isEnabled ? AppColors.primary : const Color(0xFF94A3B8),
            ),
            const SizedBox(width: 5),
            Text(
              '+ Add Branch',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isEnabled ? AppColors.primary : const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
