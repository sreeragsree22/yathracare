import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/widgets/app_asset_image.dart';
import 'package:yathra_care/core/widgets/app_bottom_nav_bar.dart';
import 'package:yathra_care/features/home/providers/home_providers.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/presentation/widgets/wishlist_card_widget.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(wishlistProvider.notifier).fetchFavorites();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentTab = ref.watch(currentTabProvider);
    final searchQuery = ref.watch(wishlistSearchQueryProvider);
    final allWishlistItems = ref.watch(wishlistProvider);
    final isLoading = ref.watch(wishlistLoadingProvider);
    final error = ref.watch(wishlistErrorProvider);

    // Apply Search Filter
    final filteredItems = allWishlistItems.where((item) {
      if (searchQuery.isEmpty) return true;
      final q = searchQuery.toLowerCase();
      return item.name.toLowerCase().contains(q) ||
          item.categoryName.toLowerCase().contains(q) ||
          item.locationText.toLowerCase().contains(q);
    }).toList();

    // Group items by categoryKey while preserving order of insertion
    final Map<String, List<WishlistItemModel>> groupedItems = {};
    for (final item in filteredItems) {
      groupedItems.putIfAbsent(item.categoryKey, () => []).add(item);
    }

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (val) =>
                    ref.read(wishlistSearchQueryProvider.notifier).state = val,
                style: TextStyle(fontSize: 15.0, color: cs.onSurface),
                decoration: InputDecoration(
                  hintText: 'Search in Favorites...',
                  hintStyle:
                      TextStyle(fontSize: 14.0, color: cs.onSurfaceVariant),
                  border: InputBorder.none,
                ),
              )
            : Text(
                'Wishlist',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search_rounded,
              color: cs.onSurface,
            ),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                  ref.read(wishlistSearchQueryProvider.notifier).state = '';
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: cs.primary,
          onRefresh: () =>
              ref.read(wishlistProvider.notifier).fetchFavorites(),
          child: _buildBody(
            context,
            isLoading: isLoading,
            error: error,
            allWishlistItems: allWishlistItems,
            filteredItems: filteredItems,
            groupedItems: groupedItems,
            searchQuery: searchQuery,
            cs: cs,
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentTab,
        onTapTab: (index) {
          ref.read(currentTabProvider.notifier).state = index;
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        },
        onTapSos: () {},
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required bool isLoading,
    required String? error,
    required List<WishlistItemModel> allWishlistItems,
    required List<WishlistItemModel> filteredItems,
    required Map<String, List<WishlistItemModel>> groupedItems,
    required String searchQuery,
    required ColorScheme cs,
  }) {
    if (isLoading && allWishlistItems.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: cs.primary),
      );
    }

    if (error != null && allWishlistItems.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 54.0,
                color: cs.error,
              ),
              const SizedBox(height: 12.0),
              Text(
                'Unable to Load Favorites',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 6.0),
              Text(
                error,
                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16.0),
              ElevatedButton.icon(
                onPressed: () =>
                    ref.read(wishlistProvider.notifier).fetchFavorites(),
                icon: const Icon(Icons.refresh, size: 16.0),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (filteredItems.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 40.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.favorite_border_rounded,
                size: 64.0,
                color: cs.onSurfaceVariant.withAlpha(120),
              ),
              const SizedBox(height: 16.0),
              Text(
                searchQuery.isEmpty
                    ? 'Your Wishlist is Empty'
                    : 'No items match your search',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                searchQuery.isEmpty
                    ? 'Tap the heart icon on any service card to add it to your wishlist.'
                    : 'Try searching for a different shop, category, or location.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: cs.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      itemCount: groupedItems.keys.length,
      itemBuilder: (context, sectionIndex) {
        final categoryKey = groupedItems.keys.elementAt(sectionIndex);
        final itemsInCategory = groupedItems[categoryKey]!;
        final firstItem = itemsInCategory.first;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Header Row: Circular Icon + Category Name
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: Row(
                children: [
                  Container(
                    width: 32.0,
                    height: 32.0,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: cs.outline.withAlpha(80),
                        width: 0.8,
                      ),
                    ),
                    child: Center(
                      child: AppAssetImage(
                        path: firstItem.categoryIconPath,
                        width: 20.0,
                        height: 20.0,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Text(
                    firstItem.categoryName,
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
            ),

            // List of Cards for this category
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: itemsInCategory.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12.0),
              itemBuilder: (context, cardIndex) {
                final item = itemsInCategory[cardIndex];
                return WishlistCardWidget(item: item);
              },
            ),
            const SizedBox(height: 16.0),
          ],
        );
      },
    );
  }
}
