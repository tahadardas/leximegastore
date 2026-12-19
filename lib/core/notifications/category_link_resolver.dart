import '../../features/categories/domain/entities/category_entity.dart';
import '../deeplink/share_links.dart';

/// Turns whatever an admin pastes into a category id the app can open.
///
/// Accepted inputs:
/// - a plain id: `33`
/// - a share link: `https://leximega.store/s/c/33`
/// - an in-app path: `/categories/33/products`
/// - a store category URL: `https://leximega.store/product-category/<slug>/`
///   (matched by slug against [categories])
abstract final class CategoryLinkResolver {
  static int? resolve(String input, List<CategoryEntity> categories) {
    final value = input.trim();
    if (value.isEmpty) {
      return null;
    }

    final plain = int.tryParse(value);
    if (plain != null) {
      return plain > 0 ? plain : null;
    }

    final uri = Uri.tryParse(value);
    if (uri == null) {
      return null;
    }

    final shareTarget = ShareLinks.parseUri(uri);
    if (shareTarget != null && shareTarget.type == ShareLinkTypes.category) {
      final id = int.tryParse(shareTarget.id);
      if (id != null && id > 0) {
        return id;
      }
    }

    final segments = uri.pathSegments
        .where((segment) => segment.trim().isNotEmpty)
        .toList(growable: false);

    // /categories/33/products
    final categoriesIndex = segments.indexOf('categories');
    if (categoriesIndex >= 0 && categoriesIndex + 1 < segments.length) {
      final id = int.tryParse(segments[categoriesIndex + 1]);
      if (id != null && id > 0) {
        return id;
      }
    }

    // /product-category/<parent>/<child>/ -> the last segment is the slug.
    final slugIndex = segments.indexOf('product-category');
    if (slugIndex >= 0 && slugIndex + 1 < segments.length) {
      final slug = _decode(segments.last).toLowerCase();
      for (final category in categories) {
        if (_decode(category.slug ?? '').toLowerCase() == slug) {
          return category.id;
        }
      }
    }

    return null;
  }

  static String _decode(String raw) {
    try {
      return Uri.decodeComponent(raw).trim();
    } catch (_) {
      return raw.trim();
    }
  }
}
