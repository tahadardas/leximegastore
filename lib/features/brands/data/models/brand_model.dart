import '../../domain/entities/brand_entity.dart';

class BrandModel extends BrandEntity {
  const BrandModel({
    required super.id,
    required super.name,
    super.slug,
    super.logoUrl,
    super.logoUrlVersioned,
    super.logoVersion,
    super.productsCount,
    super.isActive,
    super.sortOrder,
    super.updatedAt,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    final logo =
        (json['logo_url'] ??
                json['image_url'] ??
                json['logo'] ??
                json['image'] ??
                json['thumbnail'] ??
                '')
            .toString()
            .trim();

    final logoUrlVersioned = json['logo_url_versioned']?.toString() ?? '';

    final logoVersion = json['logo_version'] is int
        ? json['logo_version'] as int
        : int.tryParse(json['logo_version']?.toString() ?? '');

    final id = json['id'] is int
        ? json['id'] as int
        : int.tryParse(json['id']?.toString() ?? '') ?? 0;

    final name = json['name']?.toString() ?? '';
    final slug = json['slug']?.toString() ?? '';

    final productsCount = json['products_count'] is int
        ? json['products_count'] as int
        : int.tryParse(json['products_count']?.toString() ?? '') ?? 0;

    final isActive = json['is_active'] is bool
        ? json['is_active'] as bool
        : (json['is_active']?.toString() == '1' ||
              json['is_active']?.toString().toLowerCase() == 'true' ||
              json['is_active'] == null); // default true

    final sortOrder = json['sort_order'] is int
        ? json['sort_order'] as int
        : int.tryParse(json['sort_order']?.toString() ?? '') ?? 0;

    DateTime? updatedAt;
    if (json['updated_at'] != null) {
      updatedAt = DateTime.tryParse(json['updated_at'].toString());
    }

    return BrandModel(
      id: id,
      name: name,
      slug: slug,
      logoUrl: logo,
      logoUrlVersioned: logoUrlVersioned.isNotEmpty ? logoUrlVersioned : null,
      logoVersion: logoVersion,
      productsCount: productsCount,
      isActive: isActive,
      sortOrder: sortOrder,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'logo_url': logoUrl,
      'logo_url_versioned': logoUrlVersioned,
      'logo_version': logoVersion,
      'products_count': productsCount,
      'is_active': isActive,
      'sort_order': sortOrder,
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
