import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../app/router/app_routes.dart';
import '../../design_system/lexi_tokens.dart';
import '../../design_system/lexi_typography.dart';
import '../../shared/widgets/lexi_ui/lexi_skeleton.dart';
import 'search_controller.dart';
import 'widgets/search_category_chip.dart';
import 'widgets/search_product_tile.dart';
import 'widgets/search_suggestion_tile.dart';
import '../../l10n/l10n.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final String initialQuery;

  const SearchScreen({super.key, this.initialQuery = ''});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _focusNode = FocusNode();
    _controller.addListener(_onTextChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final notifier = ref.read(searchControllerProvider.notifier);
      notifier.trackSearchOpened();
      notifier.onQueryChanged(_controller.text);
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
    ref
        .read(searchControllerProvider.notifier)
        .onQueryChanged(_controller.text);
  }

  void _submitSearch([String? rawQuery]) {
    final query = (rawQuery ?? _controller.text).trim();
    if (query.isEmpty) {
      return;
    }

    unawaited(
      ref.read(searchControllerProvider.notifier).saveRecentSearch(query),
    );

    if (!mounted) {
      return;
    }

    context.pushNamedIfNotCurrent(
      AppRouteNames.searchResults,
      queryParameters: {'q': query},
    );
  }

  Future<void> _showClearAllDialog() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.searchClearHistoryTitle),
          content: Text(context.l10n.searchClearHistoryBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(context.l10n.searchClearAll),
            ),
          ],
        );
      },
    );

    if (shouldClear != true) {
      return;
    }

    await ref.read(searchControllerProvider.notifier).clearRecentSearches();
  }

  void _useSuggestionAndSubmit(String value) {
    _controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    unawaited(
      ref.read(searchControllerProvider.notifier).recordSuggestionClick(value),
    );
    _submitSearch(value);
  }

  void _openCategory(int categoryId, String categoryName) {
    if (categoryId <= 0) {
      return;
    }

    context.pushNamedIfNotCurrent(
      AppRouteNames.categoryProducts,
      pathParameters: {'id': '$categoryId'},
      queryParameters: {'title': categoryName},
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);
    final query = state.query.trim();
    final showRecents = query.isEmpty;

    return Directionality(
      textDirection: Directionality.of(context),
      child: Scaffold(
        backgroundColor: LexiColors.neutral100,
        body: SafeArea(
          child: Column(
            children: [
              _SearchHeaderBar(
                controller: _controller,
                focusNode: _focusNode,
                onSubmit: _submitSearch,
                onBack: () => context.pop(),
                onClearTap: () {
                  _controller.clear();
                },
              ),
              if (showRecents)
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _RecentSearchesSection(
                        recentSearches: state.recentSearches,
                        onSearchTap: _useSuggestionAndSubmit,
                        onDeleteTap: (value) {
                          ref
                              .read(searchControllerProvider.notifier)
                              .removeRecentSearch(value);
                        },
                        onClearAll: _showClearAllDialog,
                      ),
                      _TrendingSearchesSection(
                        trendingSearches: state.trendingSearches,
                        isLoading: state.isLoadingTrending,
                        onSearchTap: _useSuggestionAndSubmit,
                      ),
                      const SizedBox(height: LexiSpacing.s24),
                    ],
                  ),
                )
              else
                Expanded(
                  child: _SuggestionsSection(
                    state: state,
                    query: query,
                    onSuggestionTap: _useSuggestionAndSubmit,
                    onShowAll: () => _submitSearch(query),
                    onProductTap: (productId) {
                      unawaited(
                        ref
                            .read(searchControllerProvider.notifier)
                            .recordProductClick(productId: productId),
                      );
                      context.pushNamedIfNotCurrent(
                        AppRouteNames.product,
                        pathParameters: {'id': '$productId'},
                      );
                    },
                    onCategoryTap: _openCategory,
                    onRetry: () {
                      ref
                          .read(searchControllerProvider.notifier)
                          .onQueryChanged(_controller.text);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchHeaderBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmit;
  final VoidCallback onBack;
  final VoidCallback onClearTap;

  const _SearchHeaderBar({
    required this.controller,
    required this.focusNode,
    required this.onSubmit,
    required this.onBack,
    required this.onClearTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = controller.text.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        LexiSpacing.s8,
        LexiSpacing.s8,
        LexiSpacing.s8,
        LexiSpacing.s8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            tooltip: context.l10n.commonBack,
          ),
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: LexiColors.surface,
                borderRadius: BorderRadius.circular(LexiRadius.full),
                border: Border.all(color: LexiColors.gray200),
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textInputAction: TextInputAction.search,
                scrollPadding: EdgeInsets.zero,
                textAlignVertical: TextAlignVertical.center,
                onSubmitted: onSubmit,
                decoration: InputDecoration(
                  hintText: context.l10n.searchHint,
                  hintStyle: LexiTypography.bodyMd.copyWith(
                    color: LexiColors.neutral500,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsetsDirectional.only(
                    start: 8,
                    end: 12,
                    top: 12,
                    bottom: 12,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 20,
                    color: LexiColors.neutral500,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  suffixIcon: hasValue
                      ? IconButton(
                          tooltip: context.l10n.searchClear,
                          onPressed: onClearTap,
                          icon: Icon(
                            Icons.close,
                            size: 18,
                            color: LexiColors.gray500,
                          ),
                        )
                      : null,
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentSearchesSection extends StatelessWidget {
  final List<String> recentSearches;
  final ValueChanged<String> onSearchTap;
  final ValueChanged<String> onDeleteTap;
  final VoidCallback onClearAll;

  const _RecentSearchesSection({
    required this.recentSearches,
    required this.onSearchTap,
    required this.onDeleteTap,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            LexiSpacing.s16,
            LexiSpacing.s8,
            LexiSpacing.s16,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.searchRecent,
                  style: LexiTypography.h3.copyWith(fontSize: 16),
                ),
              ),
              if (recentSearches.isNotEmpty)
                TextButton(
                  onPressed: onClearAll,
                  child: Text(
                    context.l10n.searchClearAll,
                    style: LexiTypography.bodySm.copyWith(
                      color: LexiColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: LexiSpacing.s4),
        if (recentSearches.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s16),
            child: Text(
              context.l10n.searchNoRecent,
              style: LexiTypography.bodySm.copyWith(color: LexiColors.gray500),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s16),
            child: Wrap(
              spacing: LexiSpacing.s8,
              runSpacing: LexiSpacing.s8,
              children: recentSearches
                  .map((value) {
                    return InputChip(
                      onPressed: () => onSearchTap(value),
                      onDeleted: () => onDeleteTap(value),
                      avatar: const Icon(Icons.history, size: 16),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      label: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      shape: StadiumBorder(
                        side: BorderSide(color: LexiColors.gray200),
                      ),
                      backgroundColor: LexiColors.surface,
                      labelStyle: LexiTypography.bodySm.copyWith(
                        color: LexiColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  })
                  .toList(growable: false),
            ),
          ),
      ],
    );
  }
}

class _TrendingSearchesSection extends StatelessWidget {
  final List<String> trendingSearches;
  final bool isLoading;
  final ValueChanged<String> onSearchTap;

  const _TrendingSearchesSection({
    required this.trendingSearches,
    required this.isLoading,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(LexiSpacing.s16),
        child: LexiSkeleton(height: 100, borderRadius: 12),
      );
    }

    if (trendingSearches.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: LexiSpacing.s24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s16),
          child: Text(
            context.l10n.searchTrending,
            style: LexiTypography.h3.copyWith(fontSize: 16),
          ),
        ),
        const SizedBox(height: LexiSpacing.s8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s16),
          child: Wrap(
            spacing: LexiSpacing.s8,
            runSpacing: LexiSpacing.s8,
            children: trendingSearches
                .map((value) {
                  return ActionChip(
                    onPressed: () => onSearchTap(value),
                    avatar: const Icon(
                      Icons.local_fire_department,
                      size: 14,
                      color: LexiColors.discountRed,
                    ),
                    label: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    shape: StadiumBorder(
                      side: BorderSide(color: LexiColors.gray200),
                    ),
                    backgroundColor: LexiColors.surface,
                    labelStyle: LexiTypography.bodySm.copyWith(
                      color: LexiColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ),
      ],
    );
  }
}

class _SuggestionsSection extends StatelessWidget {
  final SearchState state;
  final String query;
  final ValueChanged<String> onSuggestionTap;
  final ValueChanged<int> onProductTap;
  final VoidCallback onShowAll;
  final void Function(int categoryId, String categoryName) onCategoryTap;
  final VoidCallback onRetry;

  const _SuggestionsSection({
    required this.state,
    required this.query,
    required this.onSuggestionTap,
    required this.onShowAll,
    required this.onProductTap,
    required this.onCategoryTap,
    required this.onRetry,
  });

  bool get _hasAnyData =>
      state.suggestions.isNotEmpty ||
      state.suggestedProducts.isNotEmpty ||
      state.suggestedCategories.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    if (query.length < 2) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(LexiSpacing.s16),
          child: Text(
            context.l10n.searchMin2Chars,
            style: LexiTypography.bodyMd.copyWith(color: LexiColors.gray500),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (state.isLoadingSuggestions) {
      return _buildSkeleton(context);
    }

    if (!_hasAnyData) {
      if (state.phase == SearchPhase.error) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(LexiSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.wifi_off_rounded,
                  size: 48,
                  color: LexiColors.neutral400,
                ),
                const SizedBox(height: LexiSpacing.s12),
                Text(
                  state.suggestionMessage ??
                      context.l10n.searchSuggestionsError,
                  style: LexiTypography.bodyMd.copyWith(
                    color: LexiColors.neutral500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: LexiSpacing.s16),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(context.l10n.commonRetry),
                ),
              ],
            ),
          ),
        );
      }

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(LexiSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 48,
                color: LexiColors.neutral400,
              ),
              const SizedBox(height: LexiSpacing.s12),
              Text(
                context.l10n.searchNoResultsFor(query),
                style: LexiTypography.bodyMd.copyWith(
                  color: LexiColors.neutral500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: LexiSpacing.s4),
              Text(
                context.l10n.searchTryDifferent,
                style: LexiTypography.bodySm.copyWith(
                  color: LexiColors.neutral400,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        LexiSpacing.s16,
        LexiSpacing.s8,
        LexiSpacing.s16,
        LexiSpacing.s16,
      ),
      children: [
        if (state.suggestions.isNotEmpty) ...[
          _SectionTitle(title: context.l10n.searchSuggestions),
          const SizedBox(height: LexiSpacing.s4),
          ...state.suggestions.map(
            (item) => SearchSuggestionTile(
              text: item.text,
              highlight: item.highlight,
              onTap: () => onSuggestionTap(item.text),
            ),
          ),
          const SizedBox(height: LexiSpacing.s16),
        ],
        if (state.suggestedProducts.isNotEmpty) ...[
          _SectionTitle(title: context.l10n.searchProducts),
          const SizedBox(height: LexiSpacing.s4),
          ...state.suggestedProducts.map(
            (item) => SearchProductTile(
              id: item.id,
              name: item.name,
              imageUrl: item.image,
              price: item.hasDiscount ? item.price : item.regularPrice,
              regularPrice: item.regularPrice,
              salePrice: item.hasDiscount ? item.salePrice : 0,
              rating: item.rating,
              reviewsCount: item.reviewsCount,
              inStock: item.inStock,
              onTap: () => onProductTap(item.id),
            ),
          ),
          const SizedBox(height: LexiSpacing.s8),
          // Only a handful are suggested here; the rest are a tap away.
          OutlinedButton(
            onPressed: onShowAll,
            child: Text(context.l10n.searchShowAllResults),
          ),
          const SizedBox(height: LexiSpacing.s16),
        ],
        if (state.suggestedCategories.isNotEmpty) ...[
          _SectionTitle(title: context.l10n.searchCategories),
          const SizedBox(height: LexiSpacing.s8),
          Wrap(
            spacing: LexiSpacing.s8,
            runSpacing: LexiSpacing.s8,
            children: state.suggestedCategories
                .map((item) {
                  return SearchCategoryChip(
                    name: item.name,
                    imageUrl: item.image,
                    onTap: () => onCategoryTap(item.id, item.name),
                  );
                })
                .toList(growable: false),
          ),
        ],
      ],
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(LexiSpacing.s16),
      children: [
        _SectionTitle(title: context.l10n.searchSuggestions),
        const SizedBox(height: LexiSpacing.s8),
        ...List.generate(
          3,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: LexiSkeleton(height: 18, borderRadius: 10),
          ),
        ),
        const SizedBox(height: LexiSpacing.s16),
        _SectionTitle(title: context.l10n.searchProducts),
        const SizedBox(height: LexiSpacing.s8),
        ...List.generate(
          3,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: _SearchProductSkeletonRow(),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: LexiTypography.h3.copyWith(fontSize: 16));
  }
}

class _SearchProductSkeletonRow extends StatelessWidget {
  const _SearchProductSkeletonRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        LexiSkeleton(width: 44, height: 44, borderRadius: 12),
        SizedBox(width: LexiSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LexiSkeleton(height: 14, borderRadius: 8),
              SizedBox(height: 6),
              LexiSkeleton(height: 12, width: 120, borderRadius: 8),
              SizedBox(height: 6),
              LexiSkeleton(height: 12, width: 90, borderRadius: 8),
            ],
          ),
        ),
      ],
    );
  }
}
