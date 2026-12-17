import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/navigation/scroll_position_store.dart';
import '../../../../core/session/app_session.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/services/share_service.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/ui/lexi_alert.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../../../../shared/widgets/lexi_ui/lexi_grid_skeleton.dart';
import '../../../../shared/widgets/product_card.dart';
import '../../../../shared/widgets/product_card_skeleton.dart';
import '../../../../ui/widgets/offline_banner.dart';
import '../../../../ui/widgets/lexi_safe_bottom.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../cart/presentation/utils/product_cart_actions.dart';
import '../../domain/entities/product_entity.dart';
import '../../../wishlist/presentation/controllers/wishlist_controller.dart';
import '../controllers/paginated_products_controller.dart';
import '../widgets/offers_masonry_grid.dart';
import '../../../quick_offers/presentation/controllers/quick_offers_controller.dart';

enum ProductsListingFilterType { home, category, brand, deals }

class ProductsListingPage extends ConsumerStatefulWidget {
  final String title;
  final ProductsListingFilterType filterType;
  final int? filterId;
  final String? filterName;
  final String initialSort;
  final String initialSearch;
  final String? shortDescription;
  final String? shareType;
  final String? shareId;

  const ProductsListingPage({
    super.key,
    required this.title,
    required this.filterType,
    this.filterId,
    this.filterName,
    this.initialSort = '',
    this.initialSearch = '',
    this.shortDescription,
    this.shareType,
    this.shareId,
  });

  @override
  ConsumerState<ProductsListingPage> createState() =>
      _ProductsListingPageState();
}

class _ProductsListingPageState extends ConsumerState<ProductsListingPage>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  static const int _perPage = 20;
  static const double _paginationThreshold = 200;
  static const int _nextPageSkeletonCount = 4;

  static const Set<String> _supportedSorts = <String>{
    'manual',
    'newest',
    'price_asc',
    'price_desc',
    'top_rated',
    'best_selling',
    'flash_deals',
    'on_sale',
  };

  Map<String, String> get _sortOptions => <String, String>{
    'manual': context.l10n.productsSortBest,
    'newest': context.l10n.productsSortNewest,
    'price_asc': context.l10n.productsSortPriceLow,
    'price_desc': context.l10n.productsSortPriceHigh,
    'top_rated': context.l10n.productsSortTopRated,
    'best_selling': context.l10n.productsSortTrending,
    'flash_deals': context.l10n.productsSortFlashDeals,
    'on_sale': context.l10n.productsSortAllDeals,
  };

  late final ScrollController _scrollController;
  late final ScrollPositionStore _scrollPositionStore;
  final TextEditingController _searchController = TextEditingController();
  Timer? _scrollDebounce;
  Timer? _dealsRefreshTimer;
  DateTime? _nextRefreshAt;
  DateTime? _lastRefreshTime;
  late final String _scrollPositionKey;
  double? _pendingScrollOffset;
  bool _scrollRestoreScheduled = false;

  late String _selectedSort;
  late String _appliedSearch;
  bool _showScrollTop = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _selectedSort = _resolveInitialSort();
    _appliedSearch = widget.initialSearch.trim();
    _scrollPositionKey = _buildScrollPositionKey();
    _scrollPositionStore = ref.read(scrollPositionStoreProvider);
    _pendingScrollOffset = _scrollPositionStore.read(_scrollPositionKey);
    _scrollController = ScrollController();
    _searchController.text = widget.initialSearch;
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
    _configureDealsAutoRefresh();
    _refreshDealsOnEntry();
  }

  @override
  void didUpdateWidget(covariant ProductsListingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final filterChanged =
        oldWidget.filterType != widget.filterType ||
        oldWidget.filterId != widget.filterId ||
        oldWidget.filterName != widget.filterName;
    final sortChanged = oldWidget.initialSort != widget.initialSort;
    final searchChanged = oldWidget.initialSearch != widget.initialSearch;
    if (!filterChanged && !sortChanged && !searchChanged) {
      return;
    }

    _selectedSort = _resolveInitialSort();
    _appliedSearch = widget.initialSearch.trim();
    if (_searchController.text != widget.initialSearch) {
      _searchController.text = widget.initialSearch;
    }
    _configureDealsAutoRefresh();
    _refreshDealsOnEntry();
    setState(() {});
  }

  @override
  void dispose() {
    _scrollDebounce?.cancel();
    _dealsRefreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _rememberScrollPosition();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isDealsPage) {
      final next = _nextRefreshAt;
      if (next != null && DateTime.now().toUtc().isAfter(next)) {
        unawaited(_refreshDealsSilently());
      }
    }
  }

  int? get _resolvedCategoryId {
    if (widget.filterType != ProductsListingFilterType.category) {
      return null;
    }
    final id = widget.filterId ?? 0;
    return id > 0 ? id : null;
  }

  int? get _resolvedBrandId {
    if (widget.filterType != ProductsListingFilterType.brand) {
      return null;
    }
    final id = widget.filterId ?? 0;
    return id > 0 ? id : null;
  }

  String get _resolvedBrandName {
    if (widget.filterType != ProductsListingFilterType.brand) {
      return '';
    }
    return (widget.filterName ?? '').trim();
  }

  bool get _showHeaderCard =>
      widget.filterType == ProductsListingFilterType.brand;

  bool get _isDealsPage => widget.filterType == ProductsListingFilterType.deals;

  PaginatedProductsQuery get _productsQuery => PaginatedProductsQuery(
    perPage: _perPage,
    search: _effectiveSearch(),
    categoryId: _resolvedCategoryId,
    brandId: _resolvedBrandId,
    brandName: _resolvedBrandName.isEmpty ? null : _resolvedBrandName,
    sort: _selectedSort,
  );

  String _resolveInitialSort() {
    final incoming = widget.initialSort.trim();
    if (incoming.isNotEmpty && _supportedSorts.contains(incoming)) {
      return incoming;
    }
    switch (widget.filterType) {
      case ProductsListingFilterType.home:
        return 'newest';
      case ProductsListingFilterType.deals:
        return 'flash_deals';
      case ProductsListingFilterType.category:
      case ProductsListingFilterType.brand:
        return 'manual';
    }
  }

  String? _effectiveSearch() {
    final value = _appliedSearch.trim();
    return value.isEmpty ? null : value;
  }

  String _buildScrollPositionKey() {
    final filterId = widget.filterId ?? 0;
    final filterName = (widget.filterName ?? '').trim().toLowerCase();
    return 'catalog:${widget.filterType.name}:$filterId:$filterName';
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    if (_pendingScrollOffset == null) {
      _rememberScrollPosition();
    }

    final shouldShow = _scrollController.offset > 700;
    if (shouldShow != _showScrollTop && mounted) {
      setState(() => _showScrollTop = shouldShow);
    }

    if (_scrollController.position.extentAfter > _paginationThreshold) {
      return;
    }

    _scrollDebounce?.cancel();
    _scrollDebounce = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) {
        return;
      }
      final state = ref.read(
        paginatedProductsControllerProvider(_productsQuery),
      );
      if (state.isLoadingInitial || state.isLoadingNext || !state.hasMore) {
        return;
      }
      unawaited(
        ref
            .read(paginatedProductsControllerProvider(_productsQuery).notifier)
            .loadNextPage(),
      );
    });
  }

  void _rememberScrollPosition() {
    if (!_scrollController.hasClients || _pendingScrollOffset != null) {
      return;
    }
    _scrollPositionStore.save(_scrollPositionKey, _scrollController.offset);
  }

  void _scheduleScrollPositionRestore() {
    if (_pendingScrollOffset == null || _scrollRestoreScheduled) {
      return;
    }

    _scrollRestoreScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollRestoreScheduled = false;
      if (!mounted || !_scrollController.hasClients) {
        return;
      }

      final savedOffset = _pendingScrollOffset;
      if (savedOffset == null) {
        return;
      }

      final position = _scrollController.position;
      final target = savedOffset.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      _scrollController.jumpTo(target.toDouble());

      if (position.maxScrollExtent + 1 >= savedOffset) {
        _pendingScrollOffset = null;
        _rememberScrollPosition();
      }
    });
  }

  Future<void> _refreshProducts() async {
    await ref
        .read(paginatedProductsControllerProvider(_productsQuery).notifier)
        .refresh();
  }

  Future<void> _refreshDealsSilently() async {
    final now = DateTime.now();
    if (_lastRefreshTime != null &&
        now.difference(_lastRefreshTime!) < const Duration(seconds: 30)) {
      final remaining =
          const Duration(seconds: 30) - now.difference(_lastRefreshTime!);
      _dealsRefreshTimer?.cancel();
      _dealsRefreshTimer = Timer(remaining, _refreshDealsSilently);
      return;
    }
    _lastRefreshTime = now;

    await ref
        .read(paginatedProductsControllerProvider(_productsQuery).notifier)
        .refreshSilently();

    try {
      final activeController = ref.read(
        activeQuickOffersRefreshControllerProvider,
      );
      await activeController.refresh(forceRefresh: true);
    } catch (_) {}
  }

  void _configureDealsAutoRefresh() {
    _dealsRefreshTimer?.cancel();
    _dealsRefreshTimer = null;
    if (!_isDealsPage) {
      return;
    }

    final now = DateTime.now().toUtc();
    final refreshAt = _nextRefreshAt;
    if (refreshAt == null) {
      return;
    }

    if (!refreshAt.isAfter(now)) {
      _scheduleImmediateRefresh();
      return;
    }

    final delay = refreshAt.difference(now) + const Duration(seconds: 1);
    if (delay > const Duration(hours: 12)) {
      return;
    }

    _dealsRefreshTimer = Timer(delay, () async {
      if (!mounted) return;
      await _refreshDealsSilently();
    });
  }

  void _scheduleImmediateRefresh() {
    _dealsRefreshTimer?.cancel();
    _dealsRefreshTimer = Timer(const Duration(seconds: 2), () async {
      if (!mounted) return;
      await _refreshDealsSilently();
    });
  }

  void _refreshDealsOnEntry() {
    if (!_isDealsPage) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isDealsPage) {
        return;
      }
      unawaited(_refreshDealsSilently());
    });
  }

  void _applySearch() {
    final next = _searchController.text.trim();
    if (next == _appliedSearch) {
      unawaited(_refreshProducts());
      return;
    }
    _appliedSearch = next;
    setState(() {});
  }

  String _totalProductsLabel(PaginatedProductsState state) {
    final formatter = NumberFormat.decimalPattern(
      Localizations.localeOf(context).languageCode,
    );
    final total = state.totalItems;
    if (total > 0) {
      return context.l10n.productsCount(formatter.format(total));
    }
    if (state.isLoadingInitial) {
      return context.l10n.productsLoading;
    }
    if (state.items.isNotEmpty) {
      return context.l10n.productsCount(formatter.format(state.items.length));
    }
    return context.l10n.productsCount('0');
  }

  Future<void> _scrollToTop() async {
    if (!_scrollController.hasClients) {
      return;
    }
    await _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    _scheduleScrollPositionRestore();
    if (_isDealsPage) {
      ref.watch(activeQuickOffersStateProvider).whenData((state) {
        final nextRefresh = state.nextRefreshAt;
        if (nextRefresh != _nextRefreshAt) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() {
              _nextRefreshAt = nextRefresh;
            });
            _configureDealsAutoRefresh();
          });
        }
      });
    }
    final productsState = ref.watch(
      paginatedProductsControllerProvider(_productsQuery),
    );
    final wishlistIds = ref.watch(wishlistIdsProvider);
    final cartItems =
        ref.watch(cartControllerProvider).valueOrNull?.items ??
        const <CartItem>[];
    final appBarTitle = widget.title;
    final shareType = (widget.shareType ?? '').trim();
    final shareId = (widget.shareId ?? '').trim();
    final canShareListing = shareType.isNotEmpty && shareId.isNotEmpty;

    return Scaffold(
      backgroundColor: LexiColors.neutral100,
      appBar: LexiAppBar(
        title: appBarTitle,
        actions: canShareListing
            ? <Widget>[
                IconButton(
                  tooltip: context.l10n.actionShare,
                  onPressed: () => ShareService.instance.shareEntity(
                    ShareEntity(
                      type: shareType,
                      id: shareId,
                      title: appBarTitle,
                    ),
                    subject: appBarTitle,
                  ),
                  icon: const Icon(Icons.share_rounded),
                ),
              ]
            : null,
      ),
      floatingActionButton: _showScrollTop
          ? FloatingActionButton.small(
              onPressed: _scrollToTop,
              backgroundColor: LexiColors.brandPrimary,
              foregroundColor: LexiColors.darkBlack,
              child: const Icon(Icons.arrow_upward_rounded),
            )
          : null,
      body: Column(
        children: [
          OfflineBanner(onRetry: _refreshProducts),
          if (_showHeaderCard) _buildHeaderCard(productsState),
          _buildSortBar(),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              LexiSpacing.md,
              0,
              LexiSpacing.md,
              LexiSpacing.sm,
            ),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _applySearch(),
              decoration: InputDecoration(
                hintText: context.l10n.productsSearchWithin,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: _applySearch,
                  icon: const Icon(Icons.search_rounded),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LexiRadius.md),
                ),
              ),
            ),
          ),
          Expanded(
            child: _buildProductsBody(
              state: productsState,
              wishlistIds: wishlistIds,
              cartItems: cartItems,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(PaginatedProductsState state) {
    final totalLabel = _totalProductsLabel(state);
    final description = (widget.shortDescription ?? '').trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(
        LexiSpacing.md,
        LexiSpacing.md,
        LexiSpacing.md,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: LexiTypography.h2.copyWith(
                    fontWeight: FontWeight.w800,
                    color: LexiColors.textPrimary,
                  ),
                ),
              ),
              if (state.isLoadingInitial)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
            ],
          ),
          const SizedBox(height: LexiSpacing.xs),
          Text(
            totalLabel,
            style: LexiTypography.body.copyWith(
              color: LexiColors.neutral600,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: LexiSpacing.s8),
            Text(
              description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: LexiTypography.bodyMd.copyWith(
                color: LexiColors.neutral600,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: LexiSpacing.md),
        ],
      ),
    );
  }

  Widget _buildSortBar() {
    return SizedBox(
      height: 52,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.fromSTEB(
          LexiSpacing.md,
          0,
          LexiSpacing.md,
          LexiSpacing.sm,
        ),
        child: Row(
          children: _sortOptions.entries
              .map((entry) {
                final selected = _selectedSort == entry.key;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: LexiSpacing.s8,
                  ),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: selected,
                    onSelected: (_) {
                      if (selected) {
                        return;
                      }
                      setState(() => _selectedSort = entry.key);
                    },
                    selectedColor: LexiColors.brandPrimary,
                    backgroundColor: LexiColors.surface,
                    labelStyle: LexiTypography.caption.copyWith(
                      color: selected
                          ? LexiColors.darkBlack
                          : LexiColors.neutral700,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(LexiRadius.full),
                      side: BorderSide(
                        color: selected
                            ? LexiColors.brandPrimary
                            : LexiColors.neutral300,
                      ),
                    ),
                  ),
                );
              })
              .toList(growable: false),
        ),
      ),
    );
  }

  int _resolveProductGridColumns(double width) {
    if (width >= 720) {
      return 4;
    }
    if (width >= 430) {
      return 3;
    }
    return 2;
  }

  ProductCardDensity _resolveProductCardDensity(int columns) {
    return columns >= 3 ? ProductCardDensity.mini : ProductCardDensity.compact;
  }

  Widget _buildProductsBody({
    required PaginatedProductsState state,
    required Set<int> wishlistIds,
    required List<CartItem> cartItems,
  }) {
    if (state.isLoadingInitial && state.items.isEmpty) {
      return const LexiGridSkeleton();
    }

    if (state.errorInitial != null && state.items.isEmpty) {
      return ErrorState(
        message: context.l10n.productsLoadFailed,
        error: state.errorInitial!,
        technicalDetails: 'source: products/listing',
        onRetry: _refreshProducts,
      );
    }

    if (state.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: LexiSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: LexiColors.neutral200.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.search,
                  size: 32,
                  color: LexiColors.neutral400,
                ),
              ),
              const SizedBox(height: LexiSpacing.lg),
              Text(
                context.l10n.productsNoMatches,
                style: LexiTypography.h3.copyWith(
                  color: LexiColors.textPrimary,
                ),
              ),
              const SizedBox(height: LexiSpacing.xs),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.xl),
                child: Text(
                  context.l10n.productsTryDifferentSearch,
                  textAlign: TextAlign.center,
                  style: LexiTypography.bodyMd.copyWith(
                    color: LexiColors.neutral600,
                  ),
                ),
              ),
              const SizedBox(height: LexiSpacing.xl),
              ElevatedButton(
                onPressed: _refreshProducts,
                style: ElevatedButton.styleFrom(
                  backgroundColor: LexiColors.brandPrimary,
                  foregroundColor: LexiColors.darkBlack,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(LexiRadius.md),
                  ),
                ),
                child: Text(context.l10n.commonRetry),
              ),
            ],
          ),
        ),
      );
    }

    final itemCount =
        state.items.length + (state.isLoadingNext ? _nextPageSkeletonCount : 0);
    final isDealsLayout = widget.filterType == ProductsListingFilterType.deals;

    Future<void> onShareProduct(ProductEntity product) async {
      await ShareService.instance.shareProductById(
        productId: product.id,
        name: product.name,
        priceText: CurrencyFormatter.formatAmountOrUnavailable(
          product.effectivePrice,
        ),
      );
    }

    Future<void> onCommentProduct(ProductEntity product) async {
      final isLoggedIn = ref.read(appSessionProvider).isLoggedIn;
      if (!isLoggedIn) {
        await LexiAlert.info(
          context,
          text: context.l10n.productsLoginToComment,
        );
        return;
      }
      if (!context.mounted) {
        return;
      }
      context.push('/product/${product.id}?focus=reviews');
    }

    Future<void> onToggleWishlist(ProductEntity product) async {
      await ref
          .read(wishlistControllerProvider.notifier)
          .toggle(product.id, product: product);
    }

    Future<void> onAddProductToCart(ProductEntity product) async {
      await handleProductCardAddToCart(
        context: context,
        ref: ref,
        product: product,
      );
    }

    Future<void> onOpenBrand(ProductEntity product) async {
      if (product.brandName.trim().isEmpty) {
        return;
      }
      context.push(
        AppRoutePaths.brandProductsFromCard(
          brandName: product.brandName,
          brandId: product.brandId,
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: isDealsLayout
              ? OffersMasonryGrid(
                  controller: _scrollController,
                  products: state.items,
                  wishlistIds: wishlistIds,
                  cartItems: cartItems,
                  isLoadingMore: state.isLoadingNext,
                  loadingPlaceholdersCount: _nextPageSkeletonCount,
                  onRefresh: _refreshProducts,
                  onProductTap: (product) =>
                      context.push('/product/${product.id}'),
                  onBrandTap: onOpenBrand,
                  onWishlistTap: onToggleWishlist,
                  onAddToCartTap: onAddProductToCart,
                  onShareTap: onShareProduct,
                  onCommentTap: onCommentProduct,
                  onCartIncrement: (p) => ref
                      .read(cartControllerProvider.notifier)
                      .increment('${p.id}'),
                  onCartDecrement: (p) => ref
                      .read(cartControllerProvider.notifier)
                      .decrement('${p.id}'),
                )
              : RefreshIndicator(
                  color: LexiColors.brandPrimary,
                  onRefresh: _refreshProducts,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = _resolveProductGridColumns(
                        constraints.maxWidth,
                      );
                      final density = _resolveProductCardDensity(columns);

                      final cartQtyByKey = {
                        for (final item in cartItems) item.cartKey: item.qty,
                      };

                      return GridView.builder(
                        key: PageStorageKey<String>(_scrollPositionKey),
                        controller: _scrollController,
                        scrollCacheExtent: const ScrollCacheExtent.pixels(800),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: LexiLayout.scrollPadding(
                          context,
                          start: LexiSpacing.md,
                          top: 0,
                          end: LexiSpacing.md,
                          bottom: 20,
                        ),
                        itemCount: itemCount,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          mainAxisExtent: ProductCard.resolveProductCardExtent(
                            viewportWidth: constraints.maxWidth,
                            columns: columns,
                          ),
                        ),
                        itemBuilder: (context, index) {
                          if (index >= state.items.length) {
                            return ProductCardSkeleton(density: density);
                          }
                          final product = state.items[index];
                          final cKey = '${product.id}';
                          final cQty = product.requiresOptionSelection
                              ? 0
                              : cartQtyByKey[cKey] ?? 0;
                          return RepaintBoundary(
                            child: ProductCard(
                              requiresOptionSelection:
                                  product.requiresOptionSelection,
                              productId: product.id,
                              density: density,
                              heroTag: 'products-grid-${product.id}',
                              name: product.name,
                              descriptionSnippet:
                                  product.shortDescription.isNotEmpty
                                  ? product.shortDescription
                                  : product.description,
                              price:
                                  CurrencyFormatter.formatAmountOrUnavailable(
                                    product.effectivePrice,
                                  ),
                              oldPrice: product.hasDiscount
                                  ? CurrencyFormatter.formatAmount(
                                      product.regularPrice,
                                    )
                                  : null,
                              imageUrls: product.effectiveCardImages,
                              rating: product.rating,
                              reviewsCount: product.reviewsCount,
                              brandName: product.brandName,
                              onBrandTap: product.brandName.trim().isNotEmpty
                                  ? () => onOpenBrand(product)
                                  : null,
                              badgeText: product.hasDiscount
                                  ? context.l10n.productsDiscountPercent(
                                      product.discountPercentage,
                                    )
                                  : null,
                              isWishlisted: wishlistIds.contains(product.id),
                              canAddToCart:
                                  product.inStock && product.effectivePrice > 0,
                              cartQty: cQty,
                              onIncrement: product.requiresOptionSelection
                                  ? null
                                  : () => ref
                                        .read(cartControllerProvider.notifier)
                                        .increment(cKey),
                              onDecrement: product.requiresOptionSelection
                                  ? null
                                  : () => ref
                                        .read(cartControllerProvider.notifier)
                                        .decrement(cKey),
                              onTap: () =>
                                  context.push('/product/${product.id}'),
                              onShare: () => onShareProduct(product),
                              onComment: () => onCommentProduct(product),
                              onWishlistToggle: () => onToggleWishlist(product),
                              onAddToCart: () => onAddProductToCart(product),
                              saleEndDate: product.saleEndDate,
                              wishlistCount: product.wishlistCount,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
        ),
        if (state.errorNext != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              LexiSpacing.md,
              LexiSpacing.sm,
              LexiSpacing.md,
              LexiSpacing.lg,
            ),
            child: TextButton.icon(
              onPressed: () {
                unawaited(
                  ref
                      .read(
                        paginatedProductsControllerProvider(
                          _productsQuery,
                        ).notifier,
                      )
                      .retryNext(),
                );
              },
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.productsLoadMoreFailed),
            ),
          ),
      ],
    );
  }
}
