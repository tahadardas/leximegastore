import '../../../product/domain/entities/product_entity.dart';

class HomeDiscoveryTabEntity {
  final int id;
  final String key;
  final String titleAr;
  final String source;
  final String iconKey;
  final String iconUrl;
  final String backgroundColor;
  final String accentColor;
  final bool isActive;
  final int sortOrder;
  final int productsCount;
  final List<ProductEntity> items;

  const HomeDiscoveryTabEntity({
    required this.id,
    required this.key,
    required this.titleAr,
    required this.source,
    this.iconKey = '',
    this.iconUrl = '',
    this.backgroundColor = '',
    this.accentColor = '',
    this.isActive = true,
    this.sortOrder = 0,
    this.productsCount = 0,
    this.items = const [],
  });
}
