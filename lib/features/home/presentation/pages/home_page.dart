import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/navigation/scroll_position_store.dart';
import '../../../../core/session/app_session.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/url_utils.dart';
import '../../../../shared/services/share_service.dart';
import '../../../../shared/ui/lexi_alert.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/lexi_network_image.dart';
import '../../../../shared/widgets/language_toggle_button.dart';
import '../../../../shared/widgets/theme_toggle_button.dart';
import '../../../../shared/widgets/loading_body_stack.dart';
import '../../../../shared/widgets/product_card.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../l10n/l10n.dart';
import '../../../../ui/widgets/offline_banner.dart';
import '../../../../shared/widgets/lexi_ui/lexi_drawer.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../cart/presentation/utils/product_cart_actions.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../categories/domain/entities/categories_strip_settings.dart';
import '../../../categories/presentation/controllers/categories_strip_controller.dart';
import '../../../product/domain/entities/product_entity.dart';
import '../../../product/presentation/controllers/paginated_products_controller.dart';
import '../../../product/presentation/widgets/product_visual_badge.dart';
import '../../../wishlist/presentation/controllers/wishlist_controller.dart';
import '../../../../core/ai/ai_tracker.dart';
import '../../domain/entities/home_ad_banner_entity.dart';
import '../../domain/entities/home_section_entity.dart';
import '../controllers/home_ad_banners_controller.dart';
import '../controllers/home_sections_controller.dart';
import '../widgets/banner_carousel_widget.dart';
import '../widgets/featured_products_carousel_widget.dart';
import '../widgets/home_section_header.dart';
import '../../../../features/notifications/presentation/widgets/notification_badge.dart';
import '../widgets/home_skeletons.dart';
import '../../../../shared/widgets/product_card_skeleton.dart';
import '../../../quick_offers/presentation/widgets/quick_offers_banner.dart';
import '../../../quick_offers/presentation/controllers/quick_offers_controller.dart';
import '../../../brands/presentation/controllers/brands_controller.dart';
import '../../../brands/presentation/widgets/brand_rail_section.dart';
import '../widgets/product_discovery_entry_section.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  static const double _homeTopBarHeight = 100;
  static const double _paginationThreshold = 420;
  static const int _nextPageSkeletonCount = 4;
  static const int _initialSkeletonCount = 8;
  static const PaginatedProductsQuery _homeProductsQuery =
      PaginatedProductsQuery.home();

  static const double _homeHeaderTightGap = 4.0;
  static const double _homeSectionGap = 8.0;
  static const double _homeSectionTightGap = 6.0;
  static const double _homeBottomSpacer = 76.0;
  static const String _scrollPositionKey = 'catalog:home';

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  late final ScrollController _scrollController;
  late final ScrollPositionStore _scrollPositionStore;

  Timer? _scrollDebounce;
  Timer? _flashDealsRefreshTimer;
  double? _pendingScrollOffset;
  bool _scrollRestoreScheduled = false;
  bool _flashDealsRefreshEnabled = false;
  int _adBannerIndex = 0;
  DateTime _lastResumeRefresh = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _scrollPositionStore = ref.read(scrollPositionStoreProvider);
    _pendingScrollOffset = _scrollPositionStore.read(_scrollPositionKey);
    _scrollController = ScrollController();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
    _configureFlashDealsRefresh(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollDebounce?.cancel();
    _flashDealsRefreshTimer?.cancel();
    _rememberScrollPosition();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final now = DateTime.now();
      if (now.difference(_lastResumeRefresh) >= const Duration(seconds: 30)) {
        _lastResumeRefresh = now;
        unawaited(_refreshHomeContent(forceRefresh: true, silent: true));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _scheduleScrollPositionRestore();
    final sectionsAsync = ref.watch(homeSectionsControllerProvider);
    final adBannersAsync = ref.watch(homeAdBannersControllerProvider);
    final categoriesStripAsync = ref.watch(categoriesStripControllerProvider);
    final wishlistIds = ref.watch(wishlistIdsProvider);
    final paginatedProductsState = ref.watch(
      paginatedProductsControllerProvider(_homeProductsQuery),
    );
    final cartItems =
        ref.watch(cartControllerProvider).valueOrNull?.items ?? const [];
    final brandsAsync = ref.watch(brandsControllerProvider);

    final sections = sectionsAsync.valueOrNull ?? const <HomeSectionEntity>[];
    final adBanners = _filterRenderableAdBanners(
      adBannersAsync.valueOrNull ?? const <HomeAdBannerEntity>[],
    );
    final buckets = _buildMerchandising(sections);
    final discoverySection = _findDiscoverySection(sections);
    final savingsProducts = _discountedProductsFrom(<ProductEntity>[
      ...buckets.selectedProducts,
      ...buckets.bannerProducts,
      ...paginatedProductsState.items,
    ]);
    final trendingProducts = _trendingProductsFrom(
      paginatedProductsState.items,
      excludedIds: <int>{
        ...buckets.selectedProducts.map((product) => product.id),
        ...savingsProducts.map((product) => product.id),
      },
    );
    final latestProducts = paginatedProductsState.items
        .take(12)
        .toList(growable: false);
    final fallbackBannerProducts = buckets.bannerProducts.isNotEmpty
        ? buckets.bannerProducts
        : sections.expand((section) => section.items).toList(growable: false);
    final displayAdBanners = adBanners.isNotEmpty
        ? adBanners
        : _buildFallbackAdBannersFromProducts(fallbackBannerProducts);
    final isTopContentLoading =
        sectionsAsync.isLoading ||
        adBannersAsync.isLoading ||
        categoriesStripAsync.isLoading;

    if (sectionsAsync.isLoading && sections.isEmpty) {
      return Scaffold(
        drawer: const LexiDrawer(),
        backgroundColor: LexiColors.background,
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: LexiSpacing.s12,
                  vertical: LexiSpacing.s12,
                ),
                child: _HomeAppBar(
                  onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                  onSubmitted: (value) {
                    if (value.isNotEmpty) {
                      context.push('/search?q=${Uri.encodeComponent(value)}');
                    }
                  },
                ),
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      LexiSpacing.s12,
                      LexiSpacing.s12,
                      LexiSpacing.s12,
                      LexiSpacing.s12,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        const HomeBannerSkeleton(),
                        const SizedBox(height: LexiSpacing.s12),
                        const SizedBox(
                          height: 200,
                          child: HomeCategoryGridSkeleton(),
                        ),
                        const SizedBox(height: LexiSpacing.s12),
                        const HomeSectionSkeleton(),
                        const SizedBox(height: LexiSpacing.s12),
                        const HomeSectionSkeleton(),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (sectionsAsync.hasError && sections.isEmpty) {
      return Scaffold(
        drawer: const LexiDrawer(),
        backgroundColor: LexiColors.background,
        body: SafeArea(
          bottom: false,
          child: ErrorState(
            message: context.l10n.homeErrorTitle,
            onRetry: () {
              unawaited(_refreshHomeContent(forceRefresh: true));
            },
          ),
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      drawer: const LexiDrawer(),
      backgroundColor: LexiColors.background,
      body: Column(
        children: [
          OfflineBanner(
            onRetry: () {
              unawaited(_refreshHomeContent(forceRefresh: true));
            },
          ),
          Expanded(
            child: LoadingBodyStack(
              isLoading: isTopContentLoading,
              topInset: MediaQuery.paddingOf(context).top + _homeTopBarHeight,
              blockTouches: false,
              overlayColor: Colors.transparent,
              child: RefreshIndicator(
                color: LexiColors.primaryYellow,
                onRefresh: () => _refreshHomeContent(forceRefresh: true),
                child: CustomScrollView(
                  key: const PageStorageKey<String>(_scrollPositionKey),
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverAppBar(
                      pinned: true,
                      elevation: 0,
                      scrolledUnderElevation: 0,
                      automaticallyImplyLeading: false,
                      backgroundColor: LexiColors.background,
                      toolbarHeight: _homeTopBarHeight,
                      titleSpacing: 0,
                      title: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: LexiSpacing.s4),
                          SizedBox(
                            width: double.infinity,
                            height: 40,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/logo_long.jpg',
                                  height: 40,
                                  fit: BoxFit.contain,
                                ),
                                const PositionedDirectional(
                                  end: LexiSpacing.s12,
                                  child: LanguageToggleButton(),
                                ),
                                const PositionedDirectional(
                                  start: LexiSpacing.s8,
                                  child: ThemeToggleButton(),
                                ),
                              ],
                            ),
                          ),
                          _SearchHeader(
                            controller: _searchController,
                            onSubmitted: _submitSearch,
                            onSearchTap: () => context.push('/search'),
                            onMenuTap: () =>
                                _scaffoldKey.currentState?.openDrawer(),
                          ),
                        ],
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        LexiSpacing.s12,
                        _homeSectionTightGap,
                        LexiSpacing.s12,
                        0,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          AnimationLimiter(
                            child: Column(
                              children: AnimationConfiguration.toStaggeredList(
                                duration: const Duration(milliseconds: 375),
                                childAnimationBuilder: (widget) =>
                                    SlideAnimation(
                                      horizontalOffset: 50.0,
                                      child: FadeInAnimation(child: widget),
                                    ),
                                children: [
                                  categoriesStripAsync.when(
                                    loading: () => const SizedBox(
                                      height: 104,
                                      child: HomeCategoryGridSkeleton(),
                                    ),
                                    error: (_, _) => const SizedBox.shrink(),
                                    data: (payload) => _NoonCategoriesGrid(
                                      categories: payload.items,
                                      settings: payload.settings,
                                      version: payload.version,
                                    ),
                                  ),
                                  const SizedBox(height: _homeSectionGap),
                                  if (adBannersAsync.isLoading &&
                                      displayAdBanners.isEmpty)
                                    const HomeBannerSkeleton(),
                                  if (displayAdBanners.isNotEmpty) ...[
                                    BannerCarouselWidget(
                                      banners: displayAdBanners,
                                      currentIndex: _adBannerIndex,
                                      onPageChanged: (value) {
                                        if (_adBannerIndex == value) {
                                          return;
                                        }
                                        setState(() => _adBannerIndex = value);
                                      },
                                      onTapBanner: (banner) {
                                        unawaited(_openAdBannerLink(banner));
                                      },
                                    ),
                                    const SizedBox(height: _homeSectionGap),
                                  ],
                                  brandsAsync.when(
                                    data: (items) {
                                      if (items.isEmpty) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: _homeSectionGap,
                                        ),
                                        child: BrandRailSection(
                                          brands: items,
                                          onBrandTap: (brand) {
                                            context.push(
                                              AppRoutePaths.brandProductsFromCard(
                                                brandName: brand.name,
                                                brandId: brand.id,
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                    loading: () => const Padding(
                                      padding: EdgeInsets.only(
                                        bottom: _homeSectionGap,
                                      ),
                                      child: BrandRailSkeleton(),
                                    ),
                                    error: (e, st) => const SizedBox.shrink(),
                                  ),
                                  ProductDiscoveryEntrySection(
                                    section: discoverySection,
                                    onTabTap: (tab) {
                                      context.push(
                                        AppRoutePaths.discoveryTabProducts(
                                          tabId: tab.id,
                                          title: tab.titleAr,
                                          key: tab.key,
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: _homeSectionGap),
                                  const QuickOffersBanner(),
                                  const SizedBox(height: _homeSectionGap),
                                  if (buckets.bannerProducts.isNotEmpty &&
                                      buckets.selectedProducts.isEmpty) ...[
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding:
                                              const EdgeInsetsDirectional.symmetric(
                                                horizontal: LexiSpacing.s4,
                                              ),
                                          child: HomeSectionHeader(
                                            title: context
                                                .l10n
                                                .homeFeaturedProducts,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        FeaturedProductsCarouselWidget(
                                          products: buckets.bannerProducts,
                                          wishlistIds: wishlistIds,
                                          cartItems: cartItems,
                                          heroTagPrefix: 'home-featured-',
                                          onProductTap: (product) {
                                            context.push(
                                              '/product/${product.id}?hero=home-featured-${product.id}',
                                            );
                                          },
                                          onBrandTap: (product) async {
                                            if (product.brandName
                                                .trim()
                                                .isEmpty) {
                                              return;
                                            }
                                            context.push(
                                              AppRoutePaths.brandProductsFromCard(
                                                brandName: product.brandName,
                                                brandId: product.brandId,
                                              ),
                                            );
                                          },
                                          onWishlistTap: (p) async {
                                            await ref
                                                .read(
                                                  wishlistControllerProvider
                                                      .notifier,
                                                )
                                                .toggle(p.id, product: p);
                                          },
                                          onAddToCartTap: _addProductToCart,
                                          onShareTap: _shareProduct,
                                          onCommentTap: _openReviewShortcut,
                                          onCartIncrement: (p) => ref
                                              .read(
                                                cartControllerProvider.notifier,
                                              )
                                              .increment('${p.id}'),
                                          onCartDecrement: (p) => ref
                                              .read(
                                                cartControllerProvider.notifier,
                                              )
                                              .decrement('${p.id}'),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: _homeSectionGap),
                                  ],
                                  if (buckets.selectedProducts.isNotEmpty) ...[
                                    _ProductRailSection(
                                      title: context.l10n.homeSuggestedProducts,
                                      products: buckets.selectedProducts,
                                      wishlistIds: wishlistIds,
                                      cartItems: cartItems,
                                      heroTagPrefix: 'home-selected-',
                                      onProductTap: (product) {
                                        context.push(
                                          '/product/${product.id}?hero=home-selected-${product.id}',
                                        );
                                      },
                                      onWishlistTap: (p) async {
                                        await ref
                                            .read(
                                              wishlistControllerProvider
                                                  .notifier,
                                            )
                                            .toggle(p.id, product: p);
                                      },
                                      onAddToCartTap: _addProductToCart,
                                      onShareTap: _shareProduct,
                                      onCommentTap: _openReviewShortcut,
                                      onCartIncrement: (p) => ref
                                          .read(cartControllerProvider.notifier)
                                          .increment('${p.id}'),
                                      onCartDecrement: (p) => ref
                                          .read(cartControllerProvider.notifier)
                                          .decrement('${p.id}'),
                                    ),
                                    const SizedBox(height: _homeSectionGap),
                                  ],
                                  if (savingsProducts.isNotEmpty) ...[
                                    _ProductRailSection(
                                      title: context.l10n.homeSavingsDeals,
                                      products: savingsProducts,
                                      wishlistIds: wishlistIds,
                                      cartItems: cartItems,
                                      heroTagPrefix: 'home-savings-',
                                      onProductTap: (product) {
                                        context.push(
                                          '/product/${product.id}?hero=home-savings-${product.id}',
                                        );
                                      },
                                      onWishlistTap: (p) async {
                                        await ref
                                            .read(
                                              wishlistControllerProvider
                                                  .notifier,
                                            )
                                            .toggle(p.id, product: p);
                                      },
                                      onAddToCartTap: _addProductToCart,
                                      onShareTap: _shareProduct,
                                      onCommentTap: _openReviewShortcut,
                                      onCartIncrement: (p) => ref
                                          .read(cartControllerProvider.notifier)
                                          .increment('${p.id}'),
                                      onCartDecrement: (p) => ref
                                          .read(cartControllerProvider.notifier)
                                          .decrement('${p.id}'),
                                    ),
                                    const SizedBox(height: _homeSectionGap),
                                  ],
                                  if (latestProducts.isNotEmpty) ...[
                                    _ProductRailSection(
                                      title: context.l10n.homeNewArrivals,
                                      products: latestProducts,
                                      wishlistIds: wishlistIds,
                                      cartItems: cartItems,
                                      heroTagPrefix: 'home-latest-',
                                      onViewAll: () => context.push(
                                        AppRoutePaths.productsWith(
                                          title: context.l10n.homeNewArrivals,
                                          sort: 'newest',
                                        ),
                                      ),
                                      onProductTap: (product) {
                                        context.push(
                                          '/product/${product.id}?hero=home-latest-${product.id}',
                                        );
                                      },
                                      onWishlistTap: (p) async {
                                        await ref
                                            .read(
                                              wishlistControllerProvider
                                                  .notifier,
                                            )
                                            .toggle(p.id, product: p);
                                      },
                                      onAddToCartTap: _addProductToCart,
                                      onShareTap: _shareProduct,
                                      onCommentTap: _openReviewShortcut,
                                      onCartIncrement: (p) => ref
                                          .read(cartControllerProvider.notifier)
                                          .increment('${p.id}'),
                                      onCartDecrement: (p) => ref
                                          .read(cartControllerProvider.notifier)
                                          .decrement('${p.id}'),
                                    ),
                                    const SizedBox(height: _homeSectionGap),
                                  ],
                                  if (trendingProducts.isNotEmpty) ...[
                                    _ProductRailSection(
                                      title: context.l10n.homeTrendingNow,
                                      products: trendingProducts,
                                      wishlistIds: wishlistIds,
                                      cartItems: cartItems,
                                      heroTagPrefix: 'home-trending-',
                                      onViewAll: () => context.push(
                                        AppRoutePaths.productsWith(
                                          title: context.l10n.homeTrendingNow,
                                          sort: 'best_selling',
                                        ),
                                      ),
                                      onProductTap: (product) {
                                        context.push(
                                          '/product/${product.id}?hero=home-trending-${product.id}',
                                        );
                                      },
                                      onWishlistTap: (p) async {
                                        await ref
                                            .read(
                                              wishlistControllerProvider
                                                  .notifier,
                                            )
                                            .toggle(p.id, product: p);
                                      },
                                      onAddToCartTap: _addProductToCart,
                                      onShareTap: _shareProduct,
                                      onCommentTap: _openReviewShortcut,
                                      onCartIncrement: (p) => ref
                                          .read(cartControllerProvider.notifier)
                                          .increment('${p.id}'),
                                      onCartDecrement: (p) => ref
                                          .read(cartControllerProvider.notifier)
                                          .decrement('${p.id}'),
                                    ),
                                  ],
                                  const SizedBox(height: _homeSectionGap),
                                ],
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ),
                    ..._buildPaginatedProductsSlivers(
                      state: paginatedProductsState,
                      wishlistIds: wishlistIds,
                      cartItems: cartItems,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    if (_pendingScrollOffset == null) {
      _rememberScrollPosition();
    }
    if (_scrollController.position.extentAfter > _paginationThreshold) {
      return;
    }

    _scrollDebounce?.cancel();
    _scrollDebounce = Timer(const Duration(milliseconds: 140), () {
      if (!mounted) {
        return;
      }
      unawaited(
        ref
            .read(
              paginatedProductsControllerProvider(_homeProductsQuery).notifier,
            )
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

      // If the products are still arriving, keep the requested offset and
      // retry on the next rebuild. Otherwise restoration is complete.
      if (position.maxScrollExtent + 1 >= savedOffset) {
        _pendingScrollOffset = null;
        _rememberScrollPosition();
      }
    });
  }

  Future<void> _refreshHomeContent({
    bool forceRefresh = false,
    bool silent = false,
  }) async {
    if (silent) {
      await Future.wait([
        ref
            .read(activeQuickOffersRefreshControllerProvider)
            .refresh(forceRefresh: forceRefresh),
        ref
            .read(homeSectionsControllerProvider.notifier)
            .refreshSilently(forceRefresh: forceRefresh),
        ref
            .read(homeAdBannersControllerProvider.notifier)
            .refreshSilently(forceRefresh: forceRefresh),
        ref
            .read(categoriesStripControllerProvider.notifier)
            .refreshSilently(forceRefresh: forceRefresh),
        ref
            .read(brandsControllerProvider.notifier)
            .refreshSilently(forceRefresh: forceRefresh),
        ref
            .read(
              paginatedProductsControllerProvider(_homeProductsQuery).notifier,
            )
            .refreshSilently(forceRefresh: forceRefresh),
      ]);
    } else {
      await Future.wait([
        ref
            .read(activeQuickOffersRefreshControllerProvider)
            .refresh(forceRefresh: forceRefresh),
        ref.read(homeSectionsControllerProvider.notifier).refresh(),
        ref.read(homeAdBannersControllerProvider.notifier).refresh(),
        ref.read(categoriesStripControllerProvider.notifier).refresh(),
        ref.read(brandsControllerProvider.notifier).refresh(),
        ref
            .read(
              paginatedProductsControllerProvider(_homeProductsQuery).notifier,
            )
            .refresh(),
      ]);
    }
  }

  HomeSectionEntity? _findDiscoverySection(List<HomeSectionEntity> sections) {
    for (final section in sections) {
      final type = section.type.trim().toLowerCase();
      final layout = section.layout.trim().toLowerCase();
      if (section.isActive &&
          (type == 'product_discovery_tabs' ||
              layout == 'circle_navigation_tabs')) {
        return section;
      }
    }
    return null;
  }

  void _configureFlashDealsRefresh(bool enabled) {
    if (_flashDealsRefreshEnabled == enabled) {
      return;
    }

    _flashDealsRefreshEnabled = enabled;
    _flashDealsRefreshTimer?.cancel();
    _flashDealsRefreshTimer = null;

    if (!enabled) {
      return;
    }

    _flashDealsRefreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) {
        return;
      }
      final state = ref.read(homeSectionsControllerProvider);
      if (state.isLoading) {
        return;
      }
      unawaited(
        ref
            .read(homeSectionsControllerProvider.notifier)
            .refreshSilently(forceRefresh: true),
      );
      unawaited(
        ref
            .read(
              paginatedProductsControllerProvider(_homeProductsQuery).notifier,
            )
            .refreshSilently(forceRefresh: true),
      );
      unawaited(
        ref
            .read(activeQuickOffersRefreshControllerProvider)
            .refreshIfVersionChanged(),
      );
    });
  }

  List<Widget> _buildPaginatedProductsSlivers({
    required PaginatedProductsState state,
    required Set<int> wishlistIds,
    required List<CartItem> cartItems,
  }) {
    final slivers = <Widget>[
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            LexiSpacing.s12,
            0,
            LexiSpacing.s12,
            LexiSpacing.s12,
          ),
          child: Text(
            context.l10n.homeAllProducts,
            style: LexiTypography.h3.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    ];

    if (state.isLoadingInitial && state.items.isEmpty) {
      final columns = _resolveProductGridColumns(
        MediaQuery.sizeOf(context).width,
      );
      final density = _resolveProductCardDensity(columns);
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s12),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => ProductCardSkeleton(density: density),
              childCount: _initialSkeletonCount,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: ProductCard.resolveProductCardExtent(
                viewportWidth: MediaQuery.sizeOf(context).width,
                columns: columns,
              ),
            ),
          ),
        ),
      );
      slivers.add(const SliverToBoxAdapter(child: _BottomScrollSpacer()));
      return slivers;
    }

    if (state.errorInitial != null && state.items.isEmpty) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              LexiSpacing.s12,
              0,
              LexiSpacing.s12,
              LexiSpacing.s12,
            ),
            child: Container(
              padding: const EdgeInsets.all(LexiSpacing.s12),
              decoration: BoxDecoration(
                color: LexiColors.surface,
                borderRadius: BorderRadius.circular(LexiRadius.card),
                border: Border.all(color: LexiColors.gray200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.homeProductsLoadFailed,
                    style: LexiTypography.body.copyWith(
                      color: LexiColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: LexiSpacing.s8),
                  Text(
                    _errorMessageOf(state.errorInitial),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: LexiTypography.caption.copyWith(
                      color: LexiColors.gray500,
                    ),
                  ),
                  const SizedBox(height: LexiSpacing.s8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () {
                        unawaited(
                          ref
                              .read(
                                paginatedProductsControllerProvider(
                                  _homeProductsQuery,
                                ).notifier,
                              )
                              .retryInitial(),
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: Text(context.l10n.commonRetry),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      slivers.add(const SliverToBoxAdapter(child: _BottomScrollSpacer()));
      return slivers;
    }

    if (state.items.isEmpty) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              LexiSpacing.s12,
              0,
              LexiSpacing.s12,
              LexiSpacing.s12,
            ),
            child: _SectionText(text: context.l10n.homeNoProductsNow),
          ),
        ),
      );
      slivers.add(const SliverToBoxAdapter(child: _BottomScrollSpacer()));
      return slivers;
    }

    final itemCount =
        state.items.length + (state.isLoadingNext ? _nextPageSkeletonCount : 0);
    final columns = _resolveProductGridColumns(
      MediaQuery.sizeOf(context).width,
    );
    final density = _resolveProductCardDensity(columns);

    final cartQtyByKey = {for (final item in cartItems) item.cartKey: item.qty};

    slivers.add(
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s12),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate((context, index) {
            if (index >= state.items.length) {
              return ProductCardSkeleton(density: density);
            }

            final product = state.items[index];
            final tag = 'home-grid-${product.id}';
            final pCartKey = '${product.id}';
            final pCartQty = product.requiresOptionSelection
                ? 0
                : cartQtyByKey[pCartKey] ?? 0;
            final visualBadge = resolveProductBadge(product);
            return RepaintBoundary(
              child: ProductCard(
                productId: product.id,
                density: density,
                heroTag: tag,
                name: product.name,
                descriptionSnippet: product.shortDescription.isNotEmpty
                    ? product.shortDescription
                    : product.description,
                price: CurrencyFormatter.formatAmountOrUnavailable(
                  product.effectivePrice,
                ),
                oldPrice: product.hasDiscount
                    ? CurrencyFormatter.formatAmount(product.regularPrice)
                    : null,
                imageUrls: product.effectiveCardImages,
                rating: product.rating,
                reviewsCount: product.reviewsCount,
                brandName: product.brandName,
                onBrandTap: product.brandName.trim().isNotEmpty
                    ? () {
                        context.push(
                          AppRoutePaths.brandProductsFromCard(
                            brandName: product.brandName,
                            brandId: product.brandId,
                          ),
                        );
                      }
                    : null,
                discountPercent: product.discountPercentage,
                badgeText: visualBadge?.label,
                isWishlisted: wishlistIds.contains(product.id),
                canAddToCart: product.inStock && product.effectivePrice > 0,
                cartQty: pCartQty,
                onIncrement: product.requiresOptionSelection
                    ? null
                    : () => ref
                          .read(cartControllerProvider.notifier)
                          .increment(pCartKey),
                onDecrement: product.requiresOptionSelection
                    ? null
                    : () => ref
                          .read(cartControllerProvider.notifier)
                          .decrement(pCartKey),
                showSaleCountdown: false,
                showAddToCartSuccessAlert: false,
                onTap: () => context.push('/product/${product.id}?hero=$tag'),
                onWishlistToggle: () async {
                  await ref
                      .read(wishlistControllerProvider.notifier)
                      .toggle(product.id, product: product);
                },
                onAddToCart: () => _addProductToCart(product),
                onShare: () => _shareProduct(product),
                onComment: () => _openReviewShortcut(product),
                saleEndDate: product.saleEndDate,
                wishlistCount: product.wishlistCount,
              ),
            );
          }, childCount: itemCount),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: ProductCard.resolveProductCardExtent(
              viewportWidth: MediaQuery.sizeOf(context).width,
              columns: columns,
            ),
          ),
        ),
      ),
    );

    if (state.errorNext != null) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              LexiSpacing.s12,
              LexiSpacing.s12,
              LexiSpacing.s12,
              0,
            ),
            child: Center(
              child: TextButton.icon(
                onPressed: () {
                  unawaited(
                    ref
                        .read(
                          paginatedProductsControllerProvider(
                            _homeProductsQuery,
                          ).notifier,
                        )
                        .retryNext(),
                  );
                },
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.homeLoadMoreFailed),
              ),
            ),
          ),
        ),
      );
    } else if (!state.hasMore) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              LexiSpacing.s12,
              LexiSpacing.s12,
              LexiSpacing.s12,
              0,
            ),
            child: Center(
              child: Text(
                context.l10n.homeNoMoreProducts,
                style: LexiTypography.caption.copyWith(
                  color: LexiColors.gray500,
                ),
              ),
            ),
          ),
        ),
      );
    }

    slivers.add(const SliverToBoxAdapter(child: _BottomScrollSpacer()));
    return slivers;
  }

  String _errorMessageOf(Object? error) {
    final text = (error ?? '').toString().trim();
    if (text.isEmpty) {
      return context.l10n.homeTryAgain;
    }
    return text;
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

  Future<void> _addProductToCart(ProductEntity product) async {
    await handleProductCardAddToCart(
      context: context,
      ref: ref,
      product: product,
    );
  }

  Future<void> _shareProduct(ProductEntity product) async {
    try {
      final result = await ShareService.instance.shareProductById(
        productId: product.id,
        name: product.name,
        priceText: CurrencyFormatter.formatAmountOrUnavailable(
          product.effectivePrice,
        ),
      );
      if (mounted && result.copiedToClipboard) {
        await LexiAlert.info(context, text: context.l10n.productShareCopied);
      }
    } catch (_) {
      if (mounted) {
        await LexiAlert.error(context, text: context.l10n.productShareFailed);
      }
    }
  }

  Future<void> _openReviewShortcut(ProductEntity product) async {
    final isLoggedIn = ref.read(appSessionProvider).isLoggedIn;
    if (!isLoggedIn) {
      await LexiAlert.info(context, text: context.l10n.homeLoginToComment);
      return;
    }
    if (!mounted) {
      return;
    }
    context.push('/product/${product.id}?focus=reviews');
  }

  void _submitSearch(String value) {
    final query = value.trim();
    if (query.isEmpty) {
      return;
    }

    ref.read(aiTrackerProvider).search(query);

    final encoded = Uri.encodeComponent(query);
    context.push('/search/results?q=$encoded');
  }

  Future<void> _openAdBannerLink(HomeAdBannerEntity banner) async {
    final target = banner.linkUrl.trim();
    if (target.isEmpty) {
      return;
    }

    if (target.startsWith('/')) {
      if (!mounted) {
        return;
      }
      context.push(target);
      return;
    }

    final normalized = normalizeNullableHttpUrl(target) ?? target;
    final uri = Uri.tryParse(normalized);
    if (uri == null) {
      return;
    }

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  _MerchandisingBuckets _buildMerchandising(List<HomeSectionEntity> sections) {
    final ordered = [...sections]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    HomeSectionEntity? heroSection;
    for (final section in ordered) {
      if (section.type == 'hero_banner') {
        heroSection = section;
        break;
      }
    }
    var bannerProducts = <ProductEntity>[];
    if (heroSection != null && heroSection.items.isNotEmpty) {
      bannerProducts = _uniqueById(
        heroSection.items,
      ).where(_isRenderablePromoBannerProduct).take(8).toList();
    }

    final selectedProducts = _uniqueById(
      ordered
          .where((section) {
            final type = section.type.trim().toLowerCase();
            return section.isActive &&
                type != 'hero_banner' &&
                type != 'product_discovery_tabs' &&
                section.items.isNotEmpty;
          })
          .expand((section) => section.items)
          .where(_isRenderablePromoBannerProduct)
          .toList(growable: false),
    ).take(12).toList(growable: false);

    return _MerchandisingBuckets(
      bannerProducts: bannerProducts,
      selectedProducts: selectedProducts,
    );
  }

  List<ProductEntity> _uniqueById(List<ProductEntity> input) {
    final seen = <int>{};
    final out = <ProductEntity>[];
    for (final item in input) {
      if (seen.add(item.id)) {
        out.add(item);
      }
    }
    return out;
  }

  List<ProductEntity> _discountedProductsFrom(List<ProductEntity> products) {
    return _uniqueById(
      products.where((product) => product.hasDiscount).toList(growable: false),
    ).take(12).toList(growable: false);
  }

  List<ProductEntity> _trendingProductsFrom(
    List<ProductEntity> products, {
    required Set<int> excludedIds,
  }) {
    final candidates = _uniqueById(
      products
          .where((product) => !excludedIds.contains(product.id))
          .where(_isRenderablePromoBannerProduct)
          .toList(growable: false),
    );
    candidates.sort((a, b) {
      final scoreA = (a.salesCount * 3) + (a.viewsCount * 2) + a.wishlistCount;
      final scoreB = (b.salesCount * 3) + (b.viewsCount * 2) + b.wishlistCount;
      if (scoreA != scoreB) {
        return scoreB.compareTo(scoreA);
      }
      return b.rating.compareTo(a.rating);
    });
    return candidates.take(12).toList(growable: false);
  }

  List<HomeAdBannerEntity> _filterRenderableAdBanners(
    List<HomeAdBannerEntity> input,
  ) {
    return input.where(_isRenderableAdBanner).toList(growable: false);
  }

  List<HomeAdBannerEntity> _buildFallbackAdBannersFromProducts(
    List<ProductEntity> products,
  ) {
    final banners = <HomeAdBannerEntity>[];
    final seen = <int>{};

    for (final product in products) {
      if (!seen.add(product.id)) {
        continue;
      }

      final image = normalizeNullableHttpUrl(
        product.primaryImageUrl ?? product.primaryImage,
      );
      if (image == null || image.trim().isEmpty) {
        continue;
      }

      final title = product.name.trim().isEmpty
          ? context.l10n.homeFeaturedOffers
          : product.name;
      final subtitle = product.brandName.trim().isEmpty
          ? context.l10n.homeShopFeatured
          : context.l10n.homeFromBrand(product.brandName.trim());
      final badge = product.hasDiscount
          ? context.l10n.homeOfferBadge
          : context.l10n.homeFeaturedBadge;

      banners.add(
        HomeAdBannerEntity(
          id: 'fallback-product-${product.id}',
          imageUrl: image,
          linkUrl:
              '/product/${product.id}?hero=home-fallback-banner-${product.id}',
          titleAr: title,
          subtitleAr: subtitle,
          badge: badge,
          isActive: true,
          sortOrder: banners.length + 1,
        ),
      );

      if (banners.length >= 4) {
        break;
      }
    }

    return banners;
  }

  bool _isRenderableAdBanner(HomeAdBannerEntity banner) {
    final image = normalizeNullableHttpUrl(banner.imageUrl);
    return image != null && image.trim().isNotEmpty;
  }

  bool _isRenderablePromoBannerProduct(ProductEntity product) {
    if (product.id <= 0) {
      return false;
    }
    if (product.name.trim().isEmpty) {
      return false;
    }
    final image = normalizeNullableHttpUrl(
      product.primaryImageUrl ?? product.primaryImage,
    );
    return image != null && image.trim().isNotEmpty;
  }
}

class _MerchandisingBuckets {
  final List<ProductEntity> bannerProducts;
  final List<ProductEntity> selectedProducts;

  const _MerchandisingBuckets({
    required this.bannerProducts,
    required this.selectedProducts,
  });
}

class _SearchHeader extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onSearchTap;
  final VoidCallback onMenuTap;
  // Removed unused callbacks

  const _SearchHeader({
    required this.controller,
    required this.onSubmitted,
    required this.onSearchTap,
    required this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        LexiSpacing.s12,
        _HomePageState._homeHeaderTightGap,
        LexiSpacing.s12,
        _HomePageState._homeHeaderTightGap,
      ),
      child: Row(
        children: [
          _TopIconButton(
            icon: Icons.menu,
            onTap: onMenuTap,
            tooltip: context.l10n.homeMenuTooltip,
          ),
          const SizedBox(width: LexiSpacing.s12),
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: LexiColors.surface,
                borderRadius: BorderRadius.circular(100),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
                border: Border.all(
                  color: LexiColors.gray200.withValues(alpha: 0.6),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: controller,
                readOnly: true,
                textInputAction: TextInputAction.search,
                onTap: onSearchTap,
                onSubmitted: onSubmitted,
                decoration: InputDecoration(
                  hintText: context.l10n.homeSearchHint,
                  hintStyle: LexiTypography.body.copyWith(
                    color: LexiColors.gray500,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsetsDirectional.only(
                    start: 8,
                    end: 12,
                    top: 12,
                    bottom: 12,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 20,
                    color: LexiColors.gray500,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: LexiSpacing.s8),
          const NotificationBadge(),
        ],
      ),
    );
  }
}

class _TopIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _TopIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LexiColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Icon(icon, size: 18, color: LexiColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductRailSection extends StatelessWidget {
  final String title;
  final List<ProductEntity> products;
  final Set<int> wishlistIds;
  final List<CartItem> cartItems;
  final String heroTagPrefix;
  final ValueChanged<ProductEntity> onProductTap;
  final Future<void> Function(ProductEntity product) onWishlistTap;
  final Future<void> Function(ProductEntity product) onAddToCartTap;
  final Future<void> Function(ProductEntity product) onShareTap;
  final Future<void> Function(ProductEntity product) onCommentTap;
  final ValueChanged<ProductEntity> onCartIncrement;
  final ValueChanged<ProductEntity> onCartDecrement;
  final VoidCallback? onViewAll;

  const _ProductRailSection({
    required this.title,
    required this.products,
    required this.wishlistIds,
    required this.cartItems,
    required this.heroTagPrefix,
    required this.onProductTap,
    required this.onWishlistTap,
    required this.onAddToCartTap,
    required this.onShareTap,
    required this.onCommentTap,
    required this.onCartIncrement,
    required this.onCartDecrement,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    final railDensity = MediaQuery.sizeOf(context).width >= 430
        ? ProductCardDensity.compact
        : ProductCardDensity.mini;

    final cartQtyByKey = {for (final item in cartItems) item.cartKey: item.qty};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: LexiSpacing.s4,
          ),
          child: HomeSectionHeader(
            title: title,
            showViewAll: onViewAll != null,
            onViewAll: onViewAll,
          ),
        ),
        const SizedBox(height: LexiSpacing.s8),
        SizedBox(
          height: ProductCard.resolveProductCardExtent(
            viewportWidth: MediaQuery.sizeOf(context).width,
            columns: 2,
          ),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final product = products[index];
              final cartKey = '${product.id}';
              final cartQty = product.requiresOptionSelection
                  ? 0
                  : cartQtyByKey[cartKey] ?? 0;
              final visualBadge = resolveProductBadge(product);

              return SizedBox(
                width: 170,
                child: RepaintBoundary(
                  child: ProductCard(
                    requiresOptionSelection: product.requiresOptionSelection,
                    productId: product.id,
                    density: railDensity,
                    heroTag: '$heroTagPrefix${product.id}',
                    name: product.name,
                    descriptionSnippet: product.shortDescription.isNotEmpty
                        ? product.shortDescription
                        : product.description,
                    price: CurrencyFormatter.formatAmountOrUnavailable(
                      product.effectivePrice,
                    ),
                    oldPrice: product.hasDiscount
                        ? CurrencyFormatter.formatAmount(product.regularPrice)
                        : null,
                    imageUrls: product.effectiveCardImages,
                    rating: product.rating,
                    reviewsCount: product.reviewsCount,
                    brandName: product.brandName,
                    onBrandTap: product.brandName.trim().isNotEmpty
                        ? () {
                            context.push(
                              AppRoutePaths.brandProductsFromCard(
                                brandName: product.brandName,
                                brandId: product.brandId,
                              ),
                            );
                          }
                        : null,
                    discountPercent: product.discountPercentage,
                    badgeText: visualBadge?.label,
                    isWishlisted: wishlistIds.contains(product.id),
                    canAddToCart: product.inStock && product.effectivePrice > 0,
                    cartQty: cartQty,
                    onIncrement: product.requiresOptionSelection
                        ? null
                        : () => onCartIncrement(product),
                    onDecrement: product.requiresOptionSelection
                        ? null
                        : () => onCartDecrement(product),
                    showAddToCartSuccessAlert: false,
                    onTap: () => onProductTap(product),
                    onWishlistToggle: () => onWishlistTap(product),
                    onAddToCart: () => onAddToCartTap(product),
                    onShare: () => onShareTap(product),
                    onComment: () => onCommentTap(product),
                    saleEndDate: product.saleEndDate,
                    wishlistCount: product.wishlistCount,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _NoonCategoriesGrid extends StatefulWidget {
  final List<CategoryEntity> categories;
  final CategoriesStripSettings? settings;
  final String version;

  const _NoonCategoriesGrid({
    required this.categories,
    this.settings,
    required this.version,
  });

  @override
  State<_NoonCategoriesGrid> createState() => _NoonCategoriesGridState();
}

class _NoonCategoriesGridState extends State<_NoonCategoriesGrid>
    with SingleTickerProviderStateMixin {
  int? _expandedParentId;

  // Auto-scroll state (Ticker-based, matching BrandRailSection approach)
  late final ScrollController _scrollController;
  late final Ticker _ticker;
  double _lastElapsedSeconds = 0.0;
  double _currentOffset = 0.0;
  bool _isHoveredOrTouched = false;
  bool _isUserInteracting = false;
  bool _isInternalScroll = false;
  Timer? _resumeTimer;
  bool _autoScrollEnabled = false;

  static const double _itemWidth = 98.0; // 90 width + 8 separator
  static const double _scrollSpeed =
      28.0; // Slightly slower than brands for calm feel

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _ticker = createTicker(_onTick);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _initAutoScroll();
    });
  }

  @override
  void didUpdateWidget(covariant _NoonCategoriesGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categories.length != widget.categories.length) {
      _ticker.stop();
      _autoScrollEnabled = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _initAutoScroll();
      });
    }
  }

  void _initAutoScroll() {
    _autoScrollEnabled = false;
    _ticker.stop();
  }

  void _onTick(Duration elapsed) {
    if (!mounted || !_scrollController.hasClients || !_autoScrollEnabled) {
      return;
    }

    final double elapsedSeconds =
        elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    final double delta = elapsedSeconds - _lastElapsedSeconds;
    _lastElapsedSeconds = elapsedSeconds;

    // Pause if user is interacting, touching, or a category is expanded
    if (_isHoveredOrTouched ||
        _isUserInteracting ||
        _expandedParentId != null) {
      return;
    }

    final display = _getDisplayCategories();
    final double loopWidth = display.length * _itemWidth;
    if (loopWidth <= 0) return;

    _currentOffset -= delta * _scrollSpeed;

    // Keep within the repeating range for infinite loop illusion
    final double minOffset = loopWidth * 5;
    final double maxOffset = loopWidth * 6;
    if (_currentOffset < minOffset || _currentOffset >= maxOffset) {
      _currentOffset = minOffset + (_currentOffset % loopWidth);
    }

    _isInternalScroll = true;
    try {
      _scrollController.jumpTo(_currentOffset);
    } finally {
      _isInternalScroll = false;
    }
  }

  void _onScrollNotification(ScrollNotification notification) {
    if (_isInternalScroll) return;

    if (notification is ScrollStartNotification) {
      _resumeTimer?.cancel();
      _isUserInteracting = true;
    } else if (notification is ScrollUpdateNotification) {
      _currentOffset = notification.metrics.pixels;
    } else if (notification is ScrollEndNotification) {
      _resumeTimer?.cancel();
      // Wrap offset back to the center of the repeated range
      final display = _getDisplayCategories();
      final double loopWidth = display.length * _itemWidth;
      if (loopWidth > 0 && _autoScrollEnabled) {
        final double currentScroll = notification.metrics.pixels;
        final double baseOffset = loopWidth * 5;
        final double offsetInLoop = currentScroll % loopWidth;
        final double wrappedOffset = baseOffset + offsetInLoop;

        _isInternalScroll = true;
        try {
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(wrappedOffset);
          }
        } finally {
          _isInternalScroll = false;
        }
        _currentOffset = wrappedOffset;
      }
      _resumeTimer = Timer(const Duration(seconds: 2), () {
        _isUserInteracting = false;
      });
    }
  }

  bool _isUncategorized(CategoryEntity category) {
    final name = category.name.trim();
    final slug = (category.slug ?? '').trim().toLowerCase();
    return slug == 'uncategorized' ||
        name == 'متفرقة' ||
        name == 'غير مصنف' ||
        name == 'Uncategorized' ||
        name.toLowerCase() == 'uncategorized';
  }

  List<CategoryEntity> _getDisplayCategories() {
    final categories = widget.categories
        .where(
          (category) =>
              category.parentId <= 0 &&
              (category.image ?? '').trim().isNotEmpty &&
              !_isUncategorized(category),
        )
        .toList(growable: false);
    categories.sort((a, b) {
      final order = a.sortOrder.compareTo(b.sortOrder);
      if (order != 0) {
        return order;
      }
      return a.name.compareTo(b.name);
    });
    return categories;
  }

  @override
  void dispose() {
    _resumeTimer?.cancel();
    _ticker.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final display = _getDisplayCategories();
    final childrenMap = _buildHomeChildrenMap(widget.categories);
    final expandedChildren = _expandedParentId == null
        ? const <CategoryEntity>[]
        : childrenMap[_expandedParentId!] ?? const <CategoryEntity>[];

    if (display.isEmpty) {
      return _SectionText(text: context.l10n.homeNoActiveCategories);
    }

    // Build the display list
    final List<CategoryEntity> displayList = display;

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MouseRegion(
            onEnter: (_) => _isHoveredOrTouched = true,
            onExit: (_) => _isHoveredOrTouched = false,
            child: Listener(
              onPointerDown: (_) => _isHoveredOrTouched = true,
              onPointerUp: (_) => _isHoveredOrTouched = false,
              onPointerCancel: (_) => _isHoveredOrTouched = false,
              child: Container(
                height: 104,
                color: parseArgbColor(
                  widget.settings?.backgroundColor,
                  Colors.transparent,
                ),
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    _onScrollNotification(notification);
                    return false;
                  },
                  child: ListView.separated(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsetsDirectional.only(start: 2, end: 2),
                    itemCount: displayList.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: LexiSpacing.s8),
                    itemBuilder: (context, index) {
                      final actualIndex = index % display.length;
                      final category = displayList[index];
                      final children =
                          childrenMap[category.id] ?? const <CategoryEntity>[];
                      final hasLoadedChildren = children.isNotEmpty;
                      final isExpanded = _expandedParentId == category.id;
                      return RepaintBoundary(
                        child: _HomeCategoryItem(
                          category: category,
                          hasChildren: hasLoadedChildren,
                          isExpanded: isExpanded,
                          index: actualIndex,
                          onTap: () => _handleParentTap(category, children),
                          settings: widget.settings,
                          version: widget.version,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          if (expandedChildren.isNotEmpty)
            _HomeCategoryChildrenDropdown(
              key: ValueKey<int>(_expandedParentId!),
              children: expandedChildren,
              onChildTap: _openCategory,
            ),
        ],
      ),
    );
  }

  Map<int, List<CategoryEntity>> _buildHomeChildrenMap(
    List<CategoryEntity> categories,
  ) {
    final map = <int, List<CategoryEntity>>{};
    for (final category in categories) {
      if (category.parentId <= 0 || _isUncategorized(category)) {
        continue;
      }
      map
          .putIfAbsent(category.parentId, () => <CategoryEntity>[])
          .add(category);
    }
    for (final entry in map.entries) {
      entry.value.sort((a, b) {
        final order = a.sortOrder.compareTo(b.sortOrder);
        if (order != 0) {
          return order;
        }
        return a.name.compareTo(b.name);
      });
    }
    return map;
  }

  void _handleParentTap(
    CategoryEntity category,
    List<CategoryEntity> children,
  ) {
    if (children.isEmpty) {
      _openCategory(category);
      return;
    }

    setState(() {
      _expandedParentId = _expandedParentId == category.id ? null : category.id;
    });
  }

  void _openCategory(CategoryEntity category) {
    context.push(
      '/categories/${category.id}/products?title=${Uri.encodeComponent(category.name)}',
    );
  }
}

class _HomeCategoryItem extends StatelessWidget {
  final CategoryEntity category;
  final bool hasChildren;
  final bool isExpanded;
  final int index;
  final VoidCallback onTap;
  final CategoriesStripSettings? settings;
  final String version;

  const _HomeCategoryItem({
    required this.category,
    required this.hasChildren,
    required this.isExpanded,
    required this.index,
    required this.onTap,
    this.settings,
    required this.version,
  });

  @override
  Widget build(BuildContext context) {
    final palette = _categoryPalette(index);
    final String imageUrl;
    final categoryImage = (category.image ?? '').trim();
    if (categoryImage.isNotEmpty) {
      final separator = categoryImage.contains('?') ? '&' : '?';
      imageUrl = '$categoryImage${separator}v=$version';
    } else {
      imageUrl = '';
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(LexiRadius.button),
      child: Container(
        width: 90,
        padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 6, 5),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: palette.circleBackground,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: palette.accent.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: imageUrl.isEmpty
                        ? Center(
                            child: Icon(
                              Icons.category_rounded,
                              size: 24,
                              color: palette.accent,
                            ),
                          )
                        : LexiNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.contain,
                          ),
                  ),
                ),
                if (hasChildren)
                  PositionedDirectional(
                    end: -2,
                    bottom: -2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: isExpanded
                            ? LexiColors.primaryYellow
                            : LexiColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: LexiColors.gray100),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 14,
                          color: isExpanded
                              ? LexiColors.brandBlack
                              : LexiColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 26,
              width: double.infinity,
              child: Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: LexiTypography.caption.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                  color: LexiColors.isDark
                      ? LexiColors.textPrimary
                      : parseArgbColor(
                          category.textColor ?? settings?.textColor,
                          LexiColors.textPrimary,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _CategoryCardPalette _categoryPalette(int index) {
    final defaultPalette = _defaultPalette(index);

    final cardBg = parseArgbColor(
      category.cardBackgroundColor ??
          category.backgroundColor ??
          settings?.cardBackgroundColor ??
          settings?.backgroundColor,
      defaultPalette.background,
    );

    final circleBg = parseArgbColor(
      category.circleBackgroundColor ??
          category.backgroundColor ??
          settings?.circleBackgroundColor,
      defaultPalette.circleBackground,
    );

    final accent = parseArgbColor(
      category.accentColor ?? settings?.accentColor,
      defaultPalette.accent,
    );

    final border = parseArgbColor(
      category.borderColor ?? settings?.cardBorderColor,
      accent.withValues(alpha: 0.28),
    );

    // The admin colours are pale tints made for the light mode.
    final dark = LexiColors.isDark;
    return _CategoryCardPalette(
      background: dark
          ? Color.alphaBlend(accent.withValues(alpha: 0.16), LexiColors.surface)
          : cardBg,
      border: border,
      // Category pictures need a light plate to stay visible.
      circleBackground: dark ? Colors.white : circleBg,
      accent: accent,
    );
  }

  _CategoryCardPalette _defaultPalette(int index) {
    final palettes = <_CategoryCardPalette>[
      _CategoryCardPalette(
        background: const Color(0xFFFFF6D8),
        border: LexiColors.brandPrimary.withValues(alpha: 0.28),
        circleBackground: LexiColors.surface,
        accent: const Color(0xFFB7791F),
      ),
      _CategoryCardPalette(
        background: Color(0xFFFFE8EA),
        border: Color(0xFFFFC4CC),
        circleBackground: LexiColors.surface,
        accent: Color(0xFFDB2777),
      ),
      _CategoryCardPalette(
        background: Color(0xFFEFF2F7),
        border: Color(0xFFD8DEE8),
        circleBackground: LexiColors.surface,
        accent: Color(0xFF475569),
      ),
    ];
    return palettes[index % palettes.length];
  }
}

class _CategoryCardPalette {
  final Color background;
  final Color border;
  final Color circleBackground;
  final Color accent;

  const _CategoryCardPalette({
    required this.background,
    required this.border,
    required this.circleBackground,
    required this.accent,
  });
}

class _HomeCategoryChildrenDropdown extends StatelessWidget {
  final List<CategoryEntity> children;
  final ValueChanged<CategoryEntity> onChildTap;

  const _HomeCategoryChildrenDropdown({
    super.key,
    required this.children,
    required this.onChildTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsetsDirectional.only(top: LexiSpacing.s8),
      padding: const EdgeInsets.all(LexiSpacing.s8),
      decoration: BoxDecoration(
        color: LexiColors.surface,
        borderRadius: BorderRadius.circular(LexiRadius.lg),
        border: Border.all(color: LexiColors.gray100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.end,
        runAlignment: WrapAlignment.end,
        spacing: LexiSpacing.s8,
        runSpacing: LexiSpacing.s8,
        children: children.map((child) {
          return InkWell(
            onTap: () => onChildTap(child),
            borderRadius: BorderRadius.circular(LexiRadius.button),
            child: Container(
              constraints: const BoxConstraints(minHeight: 36, maxWidth: 150),
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: LexiSpacing.s12,
                vertical: LexiSpacing.s8,
              ),
              decoration: BoxDecoration(
                color: LexiColors.gray50,
                borderRadius: BorderRadius.circular(LexiRadius.button),
                border: Border.all(color: LexiColors.gray100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_offer, size: 12, color: LexiColors.gray500),
                  const SizedBox(width: LexiSpacing.s4),
                  Flexible(
                    child: Text(
                      child.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LexiTypography.caption.copyWith(
                        color: LexiColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _BottomScrollSpacer extends StatelessWidget {
  const _BottomScrollSpacer();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return SizedBox(
      height: bottomInset > 0 ? 80 : _HomePageState._homeBottomSpacer,
    );
  }
}

// ignore: unused_element
class _GeneralProductsGrid extends StatelessWidget {
  final List<ProductEntity> products;
  final Set<int> wishlistIds;
  final List<CartItem> cartItems;
  final String heroTagPrefix;
  final ValueChanged<ProductEntity> onProductTap;
  final Future<void> Function(ProductEntity product) onWishlistTap;
  final Future<void> Function(ProductEntity product) onAddToCartTap;
  final Future<void> Function(ProductEntity product) onShareTap;
  final Future<void> Function(ProductEntity product) onCommentTap;
  final ValueChanged<ProductEntity> onCartIncrement;
  final ValueChanged<ProductEntity> onCartDecrement;

  const _GeneralProductsGrid({
    required this.products,
    required this.wishlistIds,
    required this.cartItems,
    required this.heroTagPrefix,
    required this.onProductTap,
    required this.onWishlistTap,
    required this.onAddToCartTap,
    required this.onShareTap,
    required this.onCommentTap,
    required this.onCartIncrement,
    required this.onCartDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final cartQtyByKey = {for (final item in cartItems) item.cartKey: item.qty};

    return GridView.builder(
      itemCount: products.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: ProductCard.resolveProductCardExtent(
          viewportWidth: MediaQuery.sizeOf(context).width,
          columns: 2,
        ),
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        final tag = '$heroTagPrefix${product.id}';
        final cartQty = product.requiresOptionSelection
            ? 0
            : cartQtyByKey['${product.id}'] ?? 0;
        return ProductCard(
          productId: product.id,
          density: ProductCardDensity.compact,
          heroTag: tag,
          name: product.name,
          descriptionSnippet: product.shortDescription.isNotEmpty
              ? product.shortDescription
              : product.description,
          price: CurrencyFormatter.formatAmountOrUnavailable(
            product.effectivePrice,
          ),
          oldPrice: product.hasDiscount
              ? CurrencyFormatter.formatAmount(product.regularPrice)
              : null,
          imageUrls: product.effectiveCardImages,
          rating: product.rating,
          reviewsCount: product.reviewsCount,
          brandName: product.brandName,
          onBrandTap: product.brandName.trim().isNotEmpty
              ? () {
                  context.push(
                    AppRoutePaths.brandProductsFromCard(
                      brandName: product.brandName,
                      brandId: product.brandId,
                    ),
                  );
                }
              : null,
          discountPercent: product.discountPercentage,
          badgeText: product.hasDiscount
              ? context.l10n.homeDiscountBadge
              : null,
          isWishlisted: wishlistIds.contains(product.id),
          canAddToCart: product.inStock && product.effectivePrice > 0,
          cartQty: cartQty,
          onIncrement: product.requiresOptionSelection
              ? null
              : () => onCartIncrement(product),
          onDecrement: product.requiresOptionSelection
              ? null
              : () => onCartDecrement(product),
          showAddToCartSuccessAlert: false,
          onTap: () => context.push('/product/${product.id}?hero=$tag'),
          onWishlistToggle: () => onWishlistTap(product),
          onAddToCart: () => onAddToCartTap(product),
          onShare: () => onShareTap(product),
          onComment: () => onCommentTap(product),
          saleEndDate: product.saleEndDate,
          wishlistCount: product.wishlistCount,
        );
      },
    );
  }
}

class _SectionText extends StatelessWidget {
  final String text;

  const _SectionText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: LexiSpacing.s8),
      child: Text(text, style: LexiTypography.body),
    );
  }
}

class _HomeAppBar extends StatelessWidget {
  final VoidCallback onMenuTap;
  // Removed unused callbacks
  final ValueChanged<String> onSubmitted;

  const _HomeAppBar({required this.onMenuTap, required this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: LexiSpacing.s8),
        SizedBox(
          width: double.infinity,
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                'assets/images/logo_long.jpg',
                height: 40,
                fit: BoxFit.contain,
              ),
              const PositionedDirectional(
                end: LexiSpacing.s8,
                child: LanguageToggleButton(),
              ),
              const PositionedDirectional(
                start: LexiSpacing.s8,
                child: ThemeToggleButton(),
              ),
            ],
          ),
        ),
        Row(
          children: [
            IconButton(
              onPressed: onMenuTap,
              icon: Icon(Icons.menu, color: LexiColors.textPrimary),
            ),
            const SizedBox(width: LexiSpacing.s8),
            Expanded(
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: LexiColors.surface,
                  borderRadius: BorderRadius.circular(LexiRadius.full),
                  border: Border.all(color: LexiColors.neutral200),
                ),
                child: TextField(
                  textInputAction: TextInputAction.search,
                  onSubmitted: onSubmitted,
                  decoration: InputDecoration(
                    hintText: context.l10n.homeSearchHint,
                    hintStyle: LexiTypography.bodySm,
                    prefixIcon: Icon(
                      Icons.search,
                      color: LexiColors.neutral500,
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: LexiSpacing.md,
                      vertical: LexiSpacing.s12,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: LexiSpacing.s8),
            const NotificationBadge(),
          ],
        ),
      ],
    );
  }
}

Color parseArgbColor(String? value, Color fallback) {
  final raw = (value ?? '').trim().replaceAll('#', '').toUpperCase();

  if (RegExp(r'^[0-9A-F]{6}$').hasMatch(raw)) {
    return Color(int.parse('FF$raw', radix: 16));
  }

  if (RegExp(r'^[0-9A-F]{8}$').hasMatch(raw)) {
    return Color(int.parse(raw, radix: 16));
  }

  return fallback;
}
