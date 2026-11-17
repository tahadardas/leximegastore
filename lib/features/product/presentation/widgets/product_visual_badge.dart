import '../../domain/entities/product_entity.dart';
import '../../../../l10n/l10n_global.dart';

class ProductVisualBadge {
  final String label;
  final String type;

  const ProductVisualBadge({required this.label, required this.type});
}

ProductVisualBadge? resolveProductBadge(
  ProductEntity product, {
  String? sectionType,
}) {
  if (product.hasDiscount && product.discountPercentage > 0) {
    return ProductVisualBadge(
      label: '-${product.discountPercentage}%',
      type: 'discount',
    );
  }

  switch ((sectionType ?? '').trim()) {
    case 'new_arrivals':
    case 'newest':
      return ProductVisualBadge(
        label: appL10n.badgeNewArrival,
        type: 'new_arrival',
      );
    case 'best_sellers':
      return ProductVisualBadge(
        label: appL10n.badgeBestSeller,
        type: 'best_seller',
      );
    case 'trending':
      return ProductVisualBadge(
        label: appL10n.badgeTrendingNow,
        type: 'trending',
      );
  }

  if (product.wishlistCount >= 5) {
    return ProductVisualBadge(label: appL10n.badgePopular, type: 'popular');
  }

  return null;
}
