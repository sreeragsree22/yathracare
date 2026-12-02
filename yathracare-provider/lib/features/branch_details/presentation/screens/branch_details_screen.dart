import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/network/network_error_handler.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/provider_bottom_nav_bar.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

/// Screen displaying the complete, real-time details of an individual branch
/// Screen displaying the complete, real-time details of an individual branch
/// fetched from GET /api/provider/branches/{branch_id}.
class BranchDetailsScreen extends ConsumerStatefulWidget {
  const BranchDetailsScreen({
    super.key,
    required this.branchId,
  });

  final String branchId;

  @override
  ConsumerState<BranchDetailsScreen> createState() =>
      _BranchDetailsScreenState();
}

class _BranchDetailsScreenState extends ConsumerState<BranchDetailsScreen> {
  bool _isPromoting = false;
  bool _isDeleting = false;

  Future<void> _handlePromote(BranchModel branch) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isPromoting = true);
    try {
      final response = await ref
          .read(branchesProvider.notifier)
          .promoteBranch(branch.id);
      if (!mounted) return;
      if (response.success) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(response.message.isNotEmpty
                ? response.message
                : 'Primary branch updated successfully'),
            backgroundColor: AppColors.success,
          ),
        );
        ref.invalidate(branchDetailsProvider(widget.branchId));
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(response.message.isNotEmpty
                ? response.message
                : 'Failed to promote branch.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPromoting = false);
    }
  }

  Future<void> _confirmAndDelete(BranchModel branch) async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    // Guard against deleting primary branch
    if (branch.isPrimary) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Primary branch cannot be deleted.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete ${branch.name}?',
          style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
              .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete this sub-branch? All configurations for this branch will be removed.',
          style: AppTextStyles.bodyMedium(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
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
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      final response = await ref
          .read(branchesProvider.notifier)
          .deleteBranch(branch.id);
      if (!mounted) return;
      if (response.success) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(response.message.isNotEmpty
                ? response.message
                : 'Branch deleted successfully'),
            backgroundColor: AppColors.success,
          ),
        );
        nav.pop(true);
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(response.message.isNotEmpty
                ? response.message
                : 'Failed to delete branch.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final branchId = widget.branchId;
    if (branchId.trim().isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Branch Details',
            style: AppTextStyles.headingMedium(color: AppColors.textPrimary),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 56,
                  color: AppColors.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Invalid Branch ID',
                  style: AppTextStyles.headingMedium(color: AppColors.textPrimary)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'No valid branch identifier was provided.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final branchAsync = ref.watch(branchDetailsProvider(branchId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Branch Details',
          style: AppTextStyles.headingMedium(color: AppColors.textPrimary),
        ),
        centerTitle: true,
        actions: [
          if (branchAsync.asData?.value != null) ...[
            Builder(
              builder: (ctx) {
                final currentBranch = branchAsync.asData!.value;
                if (currentBranch.isPrimary) return const SizedBox.shrink();
                return PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert,
                      color: AppColors.textPrimary),
                  onSelected: (val) {
                    if (val == 'promote') {
                      _handlePromote(currentBranch);
                    } else if (val == 'delete') {
                      _confirmAndDelete(currentBranch);
                    }
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(
                      value: 'promote',
                      child: Row(
                        children: [
                          Icon(Icons.star_outline_rounded,
                              color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text('Set as Primary Branch'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline,
                              color: AppColors.error, size: 20),
                          SizedBox(width: 8),
                          Text('Delete Branch',
                              style: TextStyle(color: AppColors.error)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
      body: branchAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                'Loading branch details...',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        error: (error, _) {
          final isOffline = NetworkErrorHandler.isNoInternetError(error);
          final errorMsg = NetworkErrorHandler.extractErrorMessage(error);
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isOffline
                        ? Icons.wifi_off_rounded
                        : Icons.error_outline_rounded,
                    size: 56,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isOffline ? 'Connection Error' : 'Failed to load branch details',
                    style: AppTextStyles.headingMedium(color: AppColors.textPrimary)
                        .copyWith(fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    errorMsg,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () =>
                        ref.invalidate(branchDetailsProvider(branchId)),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        data: (branch) => _buildBranchDetailsBody(context, branch),
      ),
      bottomNavigationBar: ProviderBottomNavBar(
        selectedIndex: 0,
        onTabSelected: (index) {
          if (index == 0) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else if (index == 1) {
            Navigator.of(context).pushNamed(AppRouter.sos);
          } else if (index == 2) {
            Navigator.of(context).pushNamed(AppRouter.providerProfile);
          }
        },
        onSosPressed: () => Navigator.of(context).pushNamed(AppRouter.sos),
      ),
    );
  }

  Widget _buildBranchDetailsBody(BuildContext context, BranchModel branch) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Branch Header & Status Card
          _buildHeaderCard(branch),
          const SizedBox(height: 16),

          // 2. Location & Address Card
          _buildLocationCard(branch),
          const SizedBox(height: 16),

          // 3. Contact Details Card
          _buildContactCard(branch),
          const SizedBox(height: 16),

          // 4. Operating Schedule Card
          _buildOperatingScheduleCard(branch),
          const SizedBox(height: 16),

          // 5. Enabled Service Categories Card
          _buildEnabledServicesCard(branch),
          const SizedBox(height: 24),

          // 6. Branch Management Actions (Promote / Delete)
          _buildBranchActionsCard(context, branch),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildBranchActionsCard(BuildContext context, BranchModel branch) {
    if (branch.isPrimary) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: const Color(0xFFBBF7D0), width: 1.0),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.stars_rounded,
              color: Color(0xFF16A34A),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Primary Headquarters Branch',
                    style: AppTextStyles.bodyMedium(
                      color: const Color(0xFF15803D),
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'This is your main active business location and cannot be deleted.',
                    style: AppTextStyles.caption(
                      color: const Color(0xFF166534),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Branch Actions',
            style: AppTextStyles.headingSmall(color: AppColors.textPrimary)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Manage primary status or remove this sub-branch.',
            style: AppTextStyles.bodySmall(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          // Promote Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              key: const Key('promoteBranchButton'),
              onPressed: (_isPromoting || _isDeleting)
                  ? null
                  : () => _handlePromote(branch),
              icon: _isPromoting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.star_rounded, size: 20),
              label: Text(
                _isPromoting ? 'Promoting...' : 'Set as Primary Branch (HQ)',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Delete Sub-Branch Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('deleteBranchButton'),
              onPressed: (_isPromoting || _isDeleting)
                  ? null
                  : () => _confirmAndDelete(branch),
              icon: _isDeleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.error,
                      ),
                    )
                  : const Icon(Icons.delete_outline_rounded,
                      color: AppColors.error, size: 20),
              label: Text(
                _isDeleting ? 'Deleting...' : 'Delete Sub-Branch',
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(BranchModel branch) {
    final statusText = (branch.status?.isNotEmpty ?? false)
        ? branch.status!.toUpperCase()
        : 'ACTIVE';
    final isActive = statusText == 'ACTIVE';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.store_rounded,
                  size: 28,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      branch.name.isNotEmpty ? branch.name : 'Branch Details',
                      style: AppTextStyles.headingMedium(
                              color: AppColors.textPrimary)
                          .copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: ${branch.id}',
                      style: AppTextStyles.caption(color: AppColors.textSecondary)
                          .copyWith(
                        fontFamily: 'monospace',
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),

          // Badges Row (Status, Primary, Document Verification)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Branch Status Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isActive
                        ? const Color(0xFFA5D6A7)
                        : const Color(0xFFFFCC80),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFE65100),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isActive
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFE65100),
                      ),
                    ),
                  ],
                ),
              ),

              // Primary Branch Status Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: branch.isPrimary
                      ? AppColors.badgeBackground
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: branch.isPrimary
                        ? AppColors.badgeBorder
                        : const Color(0xFFCBD5E1),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      branch.isPrimary
                          ? Icons.star_rounded
                          : Icons.account_tree_outlined,
                      size: 13,
                      color: branch.isPrimary
                          ? AppColors.badgeText
                          : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      branch.isPrimary ? 'Primary Branch' : 'Sub Branch',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: branch.isPrimary
                            ? AppColors.badgeText
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),

              // Document Verification Status Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: branch.isDocumentVerified
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: branch.isDocumentVerified
                        ? const Color(0xFFA5D6A7)
                        : const Color(0xFFFFE082),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      branch.isDocumentVerified
                          ? Icons.verified_rounded
                          : Icons.pending_actions_rounded,
                      size: 13,
                      color: branch.isDocumentVerified
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFFF57F17),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      branch.isDocumentVerified
                          ? 'Documents Verified'
                          : 'Pending Verification',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: branch.isDocumentVerified
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFF57F17),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(BranchModel branch) {
    final hasCoordinates =
        branch.latitude != null && branch.longitude != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Location & Address',
                style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                    .copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),

          // Address
          _buildInfoRow(
            icon: Icons.home_work_outlined,
            title: 'Physical Address',
            value: branch.address.isNotEmpty
                ? branch.address
                : 'No address specified',
          ),
          const SizedBox(height: 10),

          // Landmark
          if (branch.landmark.isNotEmpty) ...[
            _buildInfoRow(
              icon: Icons.place_outlined,
              title: 'Landmark',
              value: branch.landmark,
            ),
            const SizedBox(height: 10),
          ],

          // Coordinates
          if (hasCoordinates)
            _buildInfoRow(
              icon: Icons.explore_outlined,
              title: 'GPS Coordinates',
              value:
                  '${branch.latitude!.toStringAsFixed(4)}, ${branch.longitude!.toStringAsFixed(4)}',
            ),
        ],
      ),
    );
  }

  Widget _buildContactCard(BranchModel branch) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.contact_phone_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Contact Information',
                style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                    .copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),

          _buildInfoRow(
            icon: Icons.phone_outlined,
            title: 'Contact Number',
            value: branch.contactNumber.isNotEmpty
                ? branch.contactNumber
                : 'Not provided',
          ),
          const SizedBox(height: 10),

          _buildInfoRow(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'WhatsApp Number',
            value: branch.whatsappNumber.isNotEmpty
                ? branch.whatsappNumber
                : 'Not provided',
          ),
        ],
      ),
    );
  }

  Widget _buildOperatingScheduleCard(BranchModel branch) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Working Days & Hours',
                style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                    .copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),

          _buildInfoRow(
            icon: Icons.calendar_today_outlined,
            title: 'Working Days',
            value: branch.workingDays.isNotEmpty
                ? branch.workingDays
                : 'Mon-Sun',
          ),
          const SizedBox(height: 10),

          _buildInfoRow(
            icon: Icons.access_time_rounded,
            title: 'Working Hours',
            value: branch.workingHours.isNotEmpty
                ? branch.workingHours
                : '09:00 AM - 06:00 PM',
          ),
        ],
      ),
    );
  }

  Widget _buildEnabledServicesCard(BranchModel branch) {
    final categories = branch.enabledServiceCategoryIds.toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.miscellaneous_services_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Enabled Service Categories (${categories.length})',
                style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                    .copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),

          if (categories.isEmpty)
            Text(
              'No services currently enabled for this branch.',
              style: AppTextStyles.caption(color: AppColors.textSecondary),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((catId) {
                final displayName = ServiceIdentifiers.getDisplayName(catId);
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        displayName.isNotEmpty ? displayName : catId,
                        style: AppTextStyles.caption(
                          color: AppColors.primaryDark,
                        ).copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.caption(color: AppColors.textSecondary)
                    .copyWith(fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyMedium(color: AppColors.textPrimary)
                    .copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
