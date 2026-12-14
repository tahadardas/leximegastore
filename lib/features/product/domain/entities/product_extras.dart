import '../../../../l10n/l10n_global.dart';
import '../../../../core/utils/safe_parsers.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../../core/utils/url_utils.dart';

class ProductVariationOption {
  final int id;
  final String label;
  final String color;
  final double price;
  final double regularPrice;
  final double? salePrice;
  final bool isColorType;
  final bool inStock;
  final String? imageUrl;

  const ProductVariationOption({
    required this.id,
    required this.label,
    required this.color,
    this.isColorType = false,
    required this.price,
    required this.regularPrice,
    this.salePrice,
    required this.inStock,
    this.imageUrl,
  });

  factory ProductVariationOption.fromJson(Map<String, dynamic> json) {
    final storePrices = json['prices'] is Map
        ? Map<String, dynamic>.from(json['prices'] as Map)
        : const <String, dynamic>{};
    final rawPrice = parseDouble(
      json['price'] ?? _storeApiPrice(storePrices, 'price'),
    );
    final rawRegular = parseDouble(
      json['regular_price'] ?? _storeApiPrice(storePrices, 'regular_price'),
    );
    final rawSale = _nullableDouble(
      json['sale_price'] ?? _storeApiPrice(storePrices, 'sale_price'),
    );
    final stockStatus = TextNormalizer.normalize(
      json['stock_status'] ?? json['status'],
    ).toLowerCase();

    final salePrice = (rawSale != null && rawSale > 0) ? rawSale : null;
    var regularPrice = rawRegular > 0 ? rawRegular : 0.0;
    var price = rawPrice > 0 ? rawPrice : 0.0;
    if (price <= 0 && salePrice != null) {
      price = salePrice;
    }
    if (price <= 0 && regularPrice > 0) {
      price = regularPrice;
    }
    if (regularPrice <= 0 && price > 0) {
      regularPrice = price;
    }

    final label = (json['label'] ?? json['name'] ?? '').toString().trim();
    var color = (json['color'] ?? json['color_label'] ?? '').toString().trim();
    final attributes = json['attributes'];

    if (color.isEmpty && attributes != null) {
      color = _extractColorFromAttributes(attributes);
    }

    var finalLabel = label;
    if (finalLabel.isEmpty ||
        finalLabel.toLowerCase().contains('variation') ||
        finalLabel.contains('#')) {
      finalLabel = _extractLabelFromAttributes(attributes) ?? finalLabel;
    }

    final isColorAttr = color.isNotEmpty || _isAnyAttributeColor(attributes);

    return ProductVariationOption(
      id: parseInt(json['id']),
      label: finalLabel.isEmpty ? appL10n.variationTypeLabel : finalLabel,
      color: color,
      isColorType: isColorAttr,
      price: price,
      regularPrice: regularPrice,
      salePrice: salePrice,
      inStock:
          parseBool(json['in_stock'] ?? json['is_in_stock']) ||
          stockStatus == 'instock' ||
          stockStatus == 'in_stock' ||
          stockStatus == 'available',
      imageUrl: _extractVariationImageUrl(
        json['image_url'] ?? json['image'] ?? json['image_data'],
      ),
    );
  }
}

bool _isAnyAttributeColor(dynamic attributes) {
  if (attributes is List) {
    for (final attr in attributes) {
      if (attr is! Map) continue;
      final name = (attr['name'] ?? '').toString().toLowerCase();
      final slug = (attr['slug'] ?? '').toString().toLowerCase();
      if (name.contains('لون') ||
          name.contains('color') ||
          slug.contains('color') ||
          slug.contains('لون')) {
        return true;
      }
    }
  } else if (attributes is Map) {
    for (final entry in attributes.entries) {
      final key = entry.key.toString().toLowerCase();
      if (key.contains('color') || key.contains('لون')) return true;
    }
  }
  return false;
}

String _extractColorFromAttributes(dynamic attributes) {
  if (attributes is List) {
    for (final attr in attributes) {
      if (attr is! Map) continue;
      final name = (attr['name'] ?? '').toString().toLowerCase();
      final slug = (attr['slug'] ?? '').toString().toLowerCase();
      if (name.contains('لون') ||
          name.contains('color') ||
          slug.contains('color') ||
          slug.contains('لون')) {
        return (attr['option'] ?? '').toString().trim();
      }
    }
  } else if (attributes is Map) {
    for (final entry in attributes.entries) {
      final key = entry.key.toString().toLowerCase();
      if (key.contains('color') || key.contains('لون')) {
        return entry.value.toString().trim();
      }
    }
  }
  return '';
}

String? _extractLabelFromAttributes(dynamic attributes) {
  if (attributes is List) {
    final options = attributes
        .whereType<Map>()
        .map((e) => (e['option'] ?? '').toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (options.isNotEmpty) return options.join(', ');
  } else if (attributes is Map) {
    final options = attributes.values
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (options.isNotEmpty) return options.join(', ');
  }
  return null;
}

class ProductReviewItem {
  final int id;
  final String author;
  final String content;
  final int rating;
  final String createdAt;

  const ProductReviewItem({
    required this.id,
    required this.author,
    required this.content,
    required this.rating,
    required this.createdAt,
  });

  factory ProductReviewItem.fromJson(Map<String, dynamic> json) {
    return ProductReviewItem(
      id: parseInt(json['id']),
      author: (json['author'] ?? json['reviewer'] ?? appL10n.commonCustomer)
          .toString()
          .trim(),
      content: (json['content'] ?? json['comment'] ?? '').toString().trim(),
      rating: parseInt(json['rating']),
      createdAt: (json['created_at'] ?? json['date_created'] ?? '')
          .toString()
          .trim(),
    );
  }
}

class ProductDetailsExtras {
  final List<ProductVariationOption> variations;
  final List<ProductReviewItem> reviews;

  const ProductDetailsExtras({
    this.variations = const [],
    this.reviews = const [],
  });
}

double? _nullableDouble(dynamic raw) {
  if (raw == null) {
    return null;
  }
  final value = raw.toString().trim();
  if (value.isEmpty) {
    return null;
  }
  final parsed = parseDouble(raw);
  return parsed > 0 ? parsed : null;
}

double? _storeApiPrice(Map<String, dynamic> prices, String key) {
  if (prices.isEmpty || !prices.containsKey(key)) {
    return null;
  }

  final parsed = parseDouble(prices[key]);
  if (parsed <= 0) {
    return null;
  }

  final minorUnit = parseInt(prices['currency_minor_unit']);
  if (minorUnit <= 0) {
    return parsed;
  }

  var divisor = 1.0;
  for (var i = 0; i < minorUnit; i++) {
    divisor *= 10;
  }
  return parsed / divisor;
}

String? _extractVariationImageUrl(dynamic raw) {
  if (raw == null) {
    return null;
  }

  if (raw is String) {
    return normalizeNullableHttpUrl(raw);
  }

  if (raw is List) {
    for (final item in raw) {
      final candidate = _extractVariationImageUrl(item);
      if ((candidate ?? '').isNotEmpty) {
        return candidate;
      }
    }
    return null;
  }

  if (raw is Map) {
    final map = Map<String, dynamic>.from(raw);
    for (final key in const [
      'src',
      'url',
      'image_url',
      'thumbnail',
      'thumb',
      'medium',
      'large',
      'full',
    ]) {
      final candidate = normalizeNullableHttpUrl(map[key]?.toString());
      if ((candidate ?? '').isNotEmpty) {
        return candidate;
      }
    }

    for (final key in const ['sizes', 'image', 'images']) {
      final nested = _extractVariationImageUrl(map[key]);
      if ((nested ?? '').isNotEmpty) {
        return nested;
      }
    }
  }

  return normalizeNullableHttpUrl(raw.toString());
}
