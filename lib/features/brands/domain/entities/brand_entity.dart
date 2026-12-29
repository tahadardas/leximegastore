class BrandEntity {
  final int id;
  final String name;
  final String slug;
  final String logoUrl;
  final String? logoUrlVersioned;
  final int? logoVersion;
  final int productsCount;
  final bool isActive;
  final int sortOrder;
  final DateTime? updatedAt;

  const BrandEntity({
    required this.id,
    required this.name,
    this.slug = '',
    this.logoUrl = '',
    this.logoUrlVersioned,
    this.logoVersion,
    this.productsCount = 0,
    this.isActive = true,
    this.sortOrder = 0,
    this.updatedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BrandEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          slug == other.slug &&
          logoUrl == other.logoUrl &&
          logoUrlVersioned == other.logoUrlVersioned &&
          logoVersion == other.logoVersion &&
          productsCount == other.productsCount &&
          isActive == other.isActive &&
          sortOrder == other.sortOrder &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      slug.hashCode ^
      logoUrl.hashCode ^
      logoUrlVersioned.hashCode ^
      logoVersion.hashCode ^
      productsCount.hashCode ^
      isActive.hashCode ^
      sortOrder.hashCode ^
      updatedAt.hashCode;
}
