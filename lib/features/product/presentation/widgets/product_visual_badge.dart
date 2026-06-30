import '../../domain/entities/product_entity.dart';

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
      return const ProductVisualBadge(label: 'وصل حديثا', type: 'new_arrival');
    case 'best_sellers':
      return const ProductVisualBadge(
        label: 'الأكثر مبيعا',
        type: 'best_seller',
      );
    case 'trending':
      return const ProductVisualBadge(label: 'الرائج الآن', type: 'trending');
  }

  if (product.wishlistCount >= 5) {
    return const ProductVisualBadge(label: 'محبوب', type: 'popular');
  }

  return null;
}
