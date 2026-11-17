import '../../../../../core/utils/text_normalizer.dart';

class AdminHomeSection {
  final int id;
  final String titleAr;
  final String type;
  final int? termId;
  final String? termName;
  final int sortOrder;
  final bool isActive;
  final int itemsCount;
  final String subtitleAr;
  final String layout;
  final bool showViewAll;
  final String viewAllUrl;
  final String icon;
  final String backgroundColor;
  final String accentColor;

  const AdminHomeSection({
    required this.id,
    required this.titleAr,
    required this.type,
    required this.termId,
    required this.termName,
    required this.sortOrder,
    required this.isActive,
    required this.itemsCount,
    this.subtitleAr = '',
    this.layout = '',
    this.showViewAll = false,
    this.viewAllUrl = '',
    this.icon = '',
    this.backgroundColor = '',
    this.accentColor = '',
  });

  factory AdminHomeSection.fromJson(Map<String, dynamic> json) {
    return AdminHomeSection(
      id: (json['id'] as num?)?.toInt() ?? 0,
      titleAr: TextNormalizer.normalize(json['title_ar']),
      type: (json['type'] ?? 'manual_products').toString(),
      termId: (json['term_id'] as num?)?.toInt(),
      termName: json['term_name'] == null
          ? null
          : TextNormalizer.normalize(json['term_name']),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] == true,
      itemsCount: (json['items_count'] as num?)?.toInt() ?? 0,
      subtitleAr: TextNormalizer.normalize(json['subtitle_ar']),
      layout: (json['layout'] ?? '').toString(),
      showViewAll: json['show_view_all'] == true,
      viewAllUrl: (json['view_all_url'] ?? '').toString(),
      icon: (json['icon'] ?? '').toString(),
      backgroundColor: (json['background_color'] ?? '').toString(),
      accentColor: (json['accent_color'] ?? '').toString(),
    );
  }

  AdminHomeSection copyWith({
    String? titleAr,
    String? type,
    int? termId,
    String? termName,
    int? sortOrder,
    bool? isActive,
    int? itemsCount,
    String? subtitleAr,
    String? layout,
    bool? showViewAll,
    String? viewAllUrl,
    String? icon,
    String? backgroundColor,
    String? accentColor,
  }) {
    return AdminHomeSection(
      id: id,
      titleAr: titleAr ?? this.titleAr,
      type: type ?? this.type,
      termId: termId ?? this.termId,
      termName: termName ?? this.termName,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      itemsCount: itemsCount ?? this.itemsCount,
      subtitleAr: subtitleAr ?? this.subtitleAr,
      layout: layout ?? this.layout,
      showViewAll: showViewAll ?? this.showViewAll,
      viewAllUrl: viewAllUrl ?? this.viewAllUrl,
      icon: icon ?? this.icon,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      accentColor: accentColor ?? this.accentColor,
    );
  }
}
