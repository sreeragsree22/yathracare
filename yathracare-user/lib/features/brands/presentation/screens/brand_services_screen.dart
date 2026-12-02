import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/brands/presentation/widgets/brand_header_banner.dart';
import 'package:yathra_care/features/brands/presentation/widgets/brand_service_centre_card.dart';
import 'package:yathra_care/features/brands/providers/brands_providers.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/workshops/presentation/screens/workshop_details_screen.dart';

class BrandServicesScreen extends ConsumerStatefulWidget {
  final String brandSlug;
  final String brandName;
  final String brandLogoPath;
  final String? brandLogoUrl;

  const BrandServicesScreen({
    super.key,
    this.brandSlug = 'maruti-suzuki',
    this.brandName = 'Maruti Suzuki',
    this.brandLogoPath = AppIcons.suzuki,
    this.brandLogoUrl,
  });

  @override
  ConsumerState<BrandServicesScreen> createState() => _BrandServicesScreenState();
}

class _BrandServicesScreenState extends ConsumerState<BrandServicesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(brandServiceCentresNotifierProvider(widget.brandSlug).notifier)
          .loadInitial();
    });

    _searchController.addListener(_onSearchChanged);
    _scrollController.addListener(_onScroll);
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        ref
            .read(brandServiceCentresNotifierProvider(widget.brandSlug).notifier)
            .setSearch(_searchController.text.trim());
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref
          .read(brandServiceCentresNotifierProvider(widget.brandSlug).notifier)
          .loadMore();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _makePhoneCall(String? phoneNumber) async {
    await PhoneDialerUtil.launchDialer(context, phoneNumber);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final state = ref.watch(brandServiceCentresNotifierProvider(widget.brandSlug));
    final notifier = ref.read(brandServiceCentresNotifierProvider(widget.brandSlug).notifier);

    final catalog = ref.watch(allServicesCatalogProvider);
    final categories = [
      {'label': 'All', 'slug': 'all'},
      ...catalog.map((c) => {'label': c.name, 'slug': c.slug}),
    ];

    final displayBrandName = state.brand?.name.isNotEmpty == true
        ? state.brand!.name
        : widget.brandName;
    final displayBrandLogoUrl = state.brand?.logoUrl;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '$displayBrandName Service Centre',
          style: TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => notifier.refresh(),
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8.0),

                // Header Banner
                BrandHeaderBanner(
                  brandName: displayBrandName,
                  brandLogoPath: widget.brandLogoPath,
                  brandLogoUrl: displayBrandLogoUrl ?? widget.brandLogoUrl,
                ),
                const SizedBox(height: 14.0),

                // Search Bar (Height 40dp matching standard)
                Container(
                  height: 40.0,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(color: cs.outline.withAlpha(50)),
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Icon(Icons.search_rounded, size: 18.0, color: cs.onSurfaceVariant),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(fontSize: 13.0, color: cs.onSurface),
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: 'Search service centres by name or location...',
                            hintStyle: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                            contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: Icon(Icons.clear_rounded, size: 18.0, color: cs.onSurfaceVariant),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            _searchController.clear();
                            notifier.setSearch('');
                          },
                        ),
                      const SizedBox(width: 8.0),
                    ],
                  ),
                ),
                const SizedBox(height: 12.0),

                // Category Filter Badges (Height 32dp matching standard)
                SizedBox(
                  height: 32.0,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8.0),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSelected = state.selectedCategory.toLowerCase() == cat['slug']!.toLowerCase();

                      return InkWell(
                        onTap: () => notifier.setCategory(cat['slug']!),
                        borderRadius: BorderRadius.circular(8.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: isSelected ? cs.primary : cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: isSelected ? cs.primary : cs.outline.withAlpha(50),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            cat['label']!,
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isSelected ? cs.onPrimary : cs.onSurface,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14.0),

                // Section Title Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Available Service Centres (${state.pagination.total > 0 ? state.pagination.total : state.serviceCentres.length})',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      '100% Genuine',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),

                // Body content: Loading / Error / Empty / List
                if (state.isLoading)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40.0),
                    child: Center(
                      child: CircularProgressIndicator(color: cs.primary),
                    ),
                  )
                else if (state.error != null && state.serviceCentres.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32.0),
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 48.0, color: AppColors.sosRed),
                        const SizedBox(height: 12.0),
                        Text(
                          state.error!,
                          style: TextStyle(fontSize: 13.5, color: cs.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12.0),
                        ElevatedButton.icon(
                          onPressed: () => notifier.refresh(),
                          icon: const Icon(Icons.refresh_rounded, size: 16.0),
                          label: const Text('Try Again'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cs.primary,
                            foregroundColor: cs.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (state.serviceCentres.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40.0),
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Icon(Icons.search_off_rounded, size: 48.0, color: cs.onSurfaceVariant),
                        const SizedBox(height: 12.0),
                        Text(
                          'No service centres found matching your search or filter.',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else ...[
                  ListView.separated(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.serviceCentres.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                    itemBuilder: (context, index) {
                      final item = state.serviceCentres[index];
                      return BrandServiceCentreCard(
                        item: item,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WorkshopDetailsScreen(
                                workshop: item.toWorkshopModel(),
                                categorySlug: item.categoryId.isNotEmpty
                                    ? item.categoryId
                                    : 'workshop',
                              ),
                            ),
                          );
                        },
                        onCallTap: () => _makePhoneCall(item.contactNumber),
                      );
                    },
                  ),
                  if (state.isLoadingMore)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(
                        child: SizedBox(
                          width: 24.0,
                          height: 24.0,
                          child: CircularProgressIndicator(strokeWidth: 2.0, color: cs.primary),
                        ),
                      ),
                    ),
                ],

                const SizedBox(height: 24.0),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentTab,
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
          Navigator.pop(context);
        },
        onTapSos: () {},
      ),
    );
  }
}
