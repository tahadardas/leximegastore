import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/safe_parsers.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../../core/utils/url_utils.dart';

part 'category_model.freezed.dart';

/// Category DTO - mirrors the Lexi API JSON shape.
@freezed
class CategoryModel with _$CategoryModel {
  const factory CategoryModel({
    required int id,
    required String name,
    String? slug,

    /// Category image URL (optional).
    String? image,

    /// Number of products in this category.
    @Default(0) int count,

    /// Parent category term id (0 means main category).
    @Default(0) int parentId,

    /// Number of direct child categories if provided by API.
    @Default(0) int childrenCount,

    /// Custom sort order.
    @Default(0) int sortOrder,

    /// Custom background color for circle on home screen.
    String? backgroundColor,

    /// Custom background color for inner circle (behind icon/image) on home screen.
    String? circleBackgroundColor,

    /// Custom accent color for icon/text on home screen.
    String? accentColor,

    /// Custom card background color.
    String? cardBackgroundColor,

    /// Custom text color.
    String? textColor,

    /// Custom card border color.
    String? borderColor,
  }) = _CategoryModel;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: parseInt(json['id']),
      name: TextNormalizer.normalize(json['name']),
      slug: json['slug'] as String?,
      image: _parseImage(json['image_url'] ?? json['image']),
      count: parseInt(json['count']),
      parentId: parseInt(
        json['parent'] ?? json['parent_id'] ?? json['parentId'],
      ),
      childrenCount: parseInt(
        json['children_count'] ?? json['childrenCount'] ?? json['child_count'],
      ),
      sortOrder: parseInt(
        json['categories_page_order_index'] ??
            json['page_order_index'] ??
            json['admin_order_index'] ??
            json['order_index'] ??
            json['sort_order'],
      ),
      backgroundColor:
          json['strip_background_color'] as String? ??
          json['background_color'] as String?,
      circleBackgroundColor:
          json['strip_circle_background_color'] as String? ??
          json['circle_background_color'] as String?,
      accentColor:
          json['strip_accent_color'] as String? ??
          json['accent_color'] as String?,
      cardBackgroundColor:
          json['strip_card_background_color'] as String? ??
          json['card_background_color'] as String?,
      textColor:
          json['strip_text_color'] as String? ?? json['text_color'] as String?,
      borderColor:
          json['strip_border_color'] as String? ??
          json['border_color'] as String?,
    );
  }
}

String? _parseImage(dynamic raw) {
  if (raw == null) return null;

  if (raw is String) {
    final value = raw.trim();
    if (value.isEmpty) return null;
    return _normalizeUrl(value);
  }

  if (raw is Map<String, dynamic>) {
    final value = (raw['src'] ?? raw['url'] ?? '').toString().trim();
    if (value.isEmpty) return null;
    return _normalizeUrl(value);
  }

  return null;
}

String _normalizeUrl(String url) {
  return normalizeHttpUrl(url);
}
