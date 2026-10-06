import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../design_system/lexi_tokens.dart';
import '../../design_system/lexi_typography.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../../shared/widgets/lexi_ui/lexi_drawer.dart';
import '../../ui/widgets/offline_banner.dart';
import '../../ui/widgets/lexi_safe_bottom.dart';
import 'domain/entities/category_entity.dart';
import 'presentation/controllers/categories_controller.dart';
import 'widgets/category_child_tile.dart';
import 'widgets/category_parent_tile.dart';

bool _isUncategorized(CategoryEntity category) {
  final name = category.name.trim();
  final slug = (category.slug ?? '').trim().toLowerCase();
  return slug == 'uncategorized' ||
      name == 'متفرقة' ||
      name == 'غير مصنف' ||
      name == 'Uncategorized' ||
      name.toLowerCase() == 'uncategorized';
}

/// Builds `{ parentId: [children...] }` for categories tree rendering.
Map<int, List<CategoryEntity>> buildChildrenMap(
  List<CategoryEntity> categories,
) {
  final map = <int, List<CategoryEntity>>{};
  for (final category in categories) {
    if (category.parentId <= 0 || _isUncategorized(category)) {
      continue;
    }
    map.putIfAbsent(category.parentId, () => <CategoryEntity>[]).add(category);
  }
  for (final entry in map.entries) {
    entry.value.sort(_sortCategories);
  }
  return map;
}

int _sortCategories(CategoryEntity a, CategoryEntity b) {
  if (a.sortOrder != b.sortOrder) {
    return a.sortOrder.compareTo(b.sortOrder);
  }
  return a.name.compareTo(b.name);
}

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesControllerProvider);

    return Scaffold(
      drawer: const LexiDrawer(),
      appBar: LexiAppBar(title: context.l10n.homeCategoriesTooltip),
      body: Column(
        children: [
          OfflineBanner(
            onRetry: () =>
                ref.read(categoriesControllerProvider.notifier).refresh(),
          ),
          Expanded(
            child: categoriesAsync.when(
              loading: () => const _CategoriesSkeleton(),
              error: (_, _) => ErrorState(
                message: context.l10n.homeCategoriesLoadFailed,
                onRetry: () {
                  ref.read(categoriesControllerProvider.notifier).refresh();
                },
              ),
              data: (categories) => _CategoriesList(
                categories: categories,
                onRefresh: () =>
                    ref.read(categoriesControllerProvider.notifier).refresh(),
                onCategoryTap: (category) => _openCategory(context, category),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openCategory(BuildContext context, CategoryEntity category) {
    context.push(
      '/categories/${category.id}/products?title=${Uri.encodeComponent(category.name)}',
    );
  }
}

class _CategoriesList extends StatefulWidget {
  final List<CategoryEntity> categories;
  final Future<void> Function() onRefresh;
  final ValueChanged<CategoryEntity> onCategoryTap;

  const _CategoriesList({
    required this.categories,
    required this.onRefresh,
    required this.onCategoryTap,
  });

  @override
  State<_CategoriesList> createState() => _CategoriesListState();
}

class _CategoriesListState extends State<_CategoriesList> {
  int? _expandedParentId;

  @override
  Widget build(BuildContext context) {
    final mainCategories =
        widget.categories
            .where((c) => c.parentId == 0 && !_isUncategorized(c))
            .toList()
          ..sort(_sortCategories);
    final childrenMap = buildChildrenMap(widget.categories);

    return RefreshIndicator(
      color: LexiColors.brandPrimary,
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        padding: LexiLayout.scrollPadding(
          context,
          start: LexiSpacing.md,
          top: LexiSpacing.md,
          end: LexiSpacing.md,
          bottom: LexiSpacing.md,
        ),
        itemCount: mainCategories.isEmpty ? 2 : mainCategories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const _CategoriesHeaderBlock();
          }

          if (mainCategories.isEmpty) {
            return const _EmptyCategories();
          }

          final parent = mainCategories[index - 1];
          final children = childrenMap[parent.id] ?? const [];
          final isExpanded = _expandedParentId == parent.id;
          final hasChildren = children.isNotEmpty || parent.childrenCount > 0;

          return Padding(
            key: ValueKey<int>(parent.id),
            padding: const EdgeInsets.only(bottom: LexiSpacing.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CategoryParentTile(
                  category: parent,
                  hasChildren: hasChildren,
                  isExpanded: isExpanded,
                  onTap: () => widget.onCategoryTap(parent),
                  onArrowTap: hasChildren
                      ? () => _toggleExpand(parent.id)
                      : null,
                ),
                _AnimatedChildrenSection(
                  isExpanded: isExpanded,
                  children: children,
                  expectedChildrenCount: parent.childrenCount,
                  onChildTap: widget.onCategoryTap,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _toggleExpand(int parentId) {
    setState(() {
      _expandedParentId = _expandedParentId == parentId ? null : parentId;
    });
  }
}

class _CategoriesHeaderBlock extends StatelessWidget {
  const _CategoriesHeaderBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(LexiSpacing.md),
          decoration: BoxDecoration(
            color: LexiColors.brandBlack,
            borderRadius: BorderRadius.circular(LexiRadius.lg),
            border: Border.all(
              color: LexiColors.brandPrimary.withValues(alpha: 0.35),
            ),
            boxShadow: LexiShadows.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: LexiColors.brandPrimary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(LexiRadius.sm),
                    ),
                    child: const Icon(
                      Icons.layers,
                      color: LexiColors.brandPrimary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: LexiSpacing.md),
                  Expanded(
                    child: Text(
                      context.l10n.categoriesIntro,
                      style: LexiTypography.bodySm.copyWith(
                        color: LexiColors.brandWhite,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: LexiSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 96,
                    maxWidth: 128,
                    minHeight: 36,
                  ),
                  child: OutlinedButton(
                    onPressed: () => context.go('/'),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: LexiColors.brandPrimary),
                      foregroundColor: LexiColors.brandPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(LexiRadius.md),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                    ),
                    child: Text(
                      context.l10n.homeTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: LexiSpacing.lg),
        Text(
          context.l10n.categoriesMain,
          style: LexiTypography.h3,
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: LexiSpacing.sm),
      ],
    );
  }
}

class _AnimatedChildrenSection extends StatelessWidget {
  final bool isExpanded;
  final List<CategoryEntity> children;
  final int expectedChildrenCount;
  final ValueChanged<CategoryEntity> onChildTap;

  const _AnimatedChildrenSection({
    required this.isExpanded,
    required this.children,
    required this.expectedChildrenCount,
    required this.onChildTap,
  });

  @override
  Widget build(BuildContext context) {
    final showChildren =
        isExpanded && (children.isNotEmpty || expectedChildrenCount > 0);

    if (!showChildren) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 26, top: 8),
      child: children.isEmpty
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(LexiSpacing.sm),
              decoration: BoxDecoration(
                color: LexiColors.neutral50,
                borderRadius: BorderRadius.circular(LexiRadius.md),
                border: Border.all(color: LexiColors.neutral200),
              ),
              child: Text(
                context.l10n.categoriesNoChildren,
                style: LexiTypography.bodySm.copyWith(
                  color: LexiColors.neutral600,
                ),
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: children.map((child) {
                return Padding(
                  key: ValueKey<int>(child.id),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CategoryChildTile(
                    category: child,
                    onTap: () => onChildTap(child),
                  ),
                );
              }).toList(),
            ),
    );
  }
}

class _EmptyCategories extends StatelessWidget {
  const _EmptyCategories();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: LexiSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.category, size: 42, color: LexiColors.neutral400),
            const SizedBox(height: LexiSpacing.sm),
            Text(context.l10n.categoriesEmpty, style: LexiTypography.bodyLg),
          ],
        ),
      ),
    );
  }
}

class _CategoriesSkeleton extends StatelessWidget {
  const _CategoriesSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: LexiLayout.scrollPadding(
        context,
        start: LexiSpacing.md,
        top: LexiSpacing.md,
        end: LexiSpacing.md,
        bottom: LexiSpacing.md,
      ),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: LexiSpacing.sm),
          padding: const EdgeInsets.all(LexiSpacing.sm),
          decoration: BoxDecoration(
            color: LexiColors.brandWhite,
            borderRadius: BorderRadius.circular(LexiRadius.lg),
            border: Border.all(color: LexiColors.neutral200),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: LexiColors.neutral200,
                  borderRadius: BorderRadius.circular(LexiRadius.sm),
                ),
              ),
              const SizedBox(width: LexiSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: 140,
                      decoration: BoxDecoration(
                        color: LexiColors.neutral200,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 80,
                      decoration: BoxDecoration(
                        color: LexiColors.neutral200,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: LexiColors.neutral200,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
