import '../../../product/domain/entities/product_entity.dart';
import 'home_discovery_tab_entity.dart';

class HomeSectionEntity {
  final int id;
  final String titleAr;
  final String type;
  final int sortOrder;
  final int? termId;
  final bool isActive;
  final String subtitleAr;
  final String layout;
  final bool showViewAll;
  final String viewAllUrl;
  final String icon;
  final String backgroundColor;
  final String accentColor;
  final List<ProductEntity> items;
  final List<HomeDiscoveryTabEntity> tabs;

  const HomeSectionEntity({
    required this.id,
    required this.titleAr,
    required this.type,
    required this.sortOrder,
    required this.items,
    this.termId,
    this.isActive = true,
    this.subtitleAr = '',
    this.layout = '',
    this.showViewAll = false,
    this.viewAllUrl = '',
    this.icon = '',
    this.backgroundColor = '',
    this.accentColor = '',
    this.tabs = const [],
  });
}
