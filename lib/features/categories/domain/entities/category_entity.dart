/// Domain entity for a category.
///
/// This is the clean, presentation-ready object used by the UI layer.
/// Created from [CategoryModel] via [CategoryModelMapper.toEntity].
class CategoryEntity {
  final int id;
  final String name;
  final String? slug;
  final String? image;
  final int count;
  final int parentId;
  final int childrenCount;
  final int sortOrder;
  final String? backgroundColor;
  final String? circleBackgroundColor;
  final String? accentColor;
  final String? cardBackgroundColor;
  final String? textColor;
  final String? borderColor;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.slug,
    this.image,
    this.count = 0,
    this.parentId = 0,
    this.childrenCount = 0,
    this.sortOrder = 0,
    this.backgroundColor,
    this.circleBackgroundColor,
    this.accentColor,
    this.cardBackgroundColor,
    this.textColor,
    this.borderColor,
  });

  /// Whether this category has a cover image.
  bool get hasImage => (image ?? '').trim().isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'CategoryEntity(id: $id, name: $name, slug: $slug, count: $count, parentId: $parentId, backgroundColor: $backgroundColor, circleBackgroundColor: $circleBackgroundColor, accentColor: $accentColor, cardBackgroundColor: $cardBackgroundColor, textColor: $textColor, borderColor: $borderColor)';
  }
}
