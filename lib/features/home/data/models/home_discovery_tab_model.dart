import '../../../product/domain/entities/product_entity.dart';
import '../../domain/entities/home_discovery_tab_entity.dart';

class HomeDiscoveryTabModel extends HomeDiscoveryTabEntity {
  const HomeDiscoveryTabModel({
    required super.id,
    required super.key,
    required super.titleAr,
    required super.source,
    required super.iconKey,
    required super.iconUrl,
    required super.backgroundColor,
    required super.accentColor,
    required super.isActive,
    required super.sortOrder,
    required super.productsCount,
    required super.items,
  });

  factory HomeDiscoveryTabModel.fromJson(
    Map<String, dynamic> json,
    List<ProductEntity> parsedItems,
  ) {
    final parsedProductsCount = json['products_count'] is int
        ? json['products_count'] as int
        : int.tryParse(json['products_count']?.toString() ?? '') ??
              parsedItems.length;

    return HomeDiscoveryTabModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      key: json['key']?.toString() ?? '',
      titleAr: json['title_ar']?.toString() ?? '',
      source: json['source']?.toString() ?? 'manual_products',
      iconKey: json['icon_key']?.toString() ?? '',
      iconUrl: json['icon_url']?.toString() ?? '',
      backgroundColor: json['background_color']?.toString() ?? '',
      accentColor: json['accent_color']?.toString() ?? '',
      isActive: json['is_active'] == null
          ? true
          : (json['is_active'] == true ||
                json['is_active'] == 1 ||
                json['is_active'] == '1'),
      sortOrder: json['sort_order'] is int
          ? json['sort_order'] as int
          : int.tryParse(json['sort_order']?.toString() ?? '') ?? 0,
      productsCount: parsedProductsCount,
      items: parsedItems,
    );
  }
}
