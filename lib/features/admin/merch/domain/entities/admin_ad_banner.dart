import '../../../../../core/utils/safe_parsers.dart';
import '../../../../../core/utils/text_normalizer.dart';

class AdminAdBanner {
  final String id;
  final String imageUrl;
  final String linkUrl;
  final String titleAr;
  final String subtitleAr;
  final String badge;
  final bool isActive;
  final int sortOrder;
  final String gradientStart;
  final String gradientEnd;
  final String ctaText;
  final String textColorHex;
  final String badgeColorHex;
  final bool showOverlay;
  final bool showTitle;
  final bool showSubtitle;
  final bool showCta;
  final bool showBadge;
  final bool showScrim;

  const AdminAdBanner({
    required this.id,
    required this.imageUrl,
    required this.linkUrl,
    required this.titleAr,
    required this.subtitleAr,
    required this.badge,
    required this.isActive,
    required this.sortOrder,
    this.gradientStart = 'FF131313',
    this.gradientEnd = 'FF2A2417',
    this.ctaText = '\u062a\u0633\u0648\u0642 \u0627\u0644\u0622\u0646',
    this.textColorHex = 'FFFFFFFF',
    this.badgeColorHex = 'FFFACB21',
    this.showOverlay = true,
    this.showTitle = true,
    this.showSubtitle = true,
    this.showCta = true,
    this.showBadge = true,
    this.showScrim = true,
  });

  factory AdminAdBanner.fromJson(Map<String, dynamic> json) {
    return AdminAdBanner(
      id: (json['id'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      linkUrl: (json['link_url'] ?? '').toString(),
      titleAr: TextNormalizer.normalize(json['title_ar']),
      subtitleAr: TextNormalizer.normalize(json['subtitle_ar']),
      badge: TextNormalizer.normalize(json['badge']),
      isActive: parseBool(json['is_active']),
      sortOrder: parseInt(json['sort_order']),
      gradientStart: (json['gradient_start'] ?? '').toString(),
      gradientEnd: (json['gradient_end'] ?? '').toString(),
      ctaText: TextNormalizer.normalize(json['cta_text']),
      textColorHex: (json['text_color'] ?? json['text_color_hex'] ?? '')
          .toString(),
      badgeColorHex: (json['badge_color'] ?? json['badge_color_hex'] ?? '')
          .toString(),
      showOverlay: json.containsKey('show_overlay')
          ? parseBool(json['show_overlay'])
          : true,
      showTitle: json.containsKey('show_title')
          ? parseBool(json['show_title'])
          : true,
      showSubtitle: json.containsKey('show_subtitle')
          ? parseBool(json['show_subtitle'])
          : true,
      showCta: json.containsKey('show_cta')
          ? parseBool(json['show_cta'])
          : true,
      showBadge: json.containsKey('show_badge')
          ? parseBool(json['show_badge'])
          : true,
      showScrim: json.containsKey('show_scrim')
          ? parseBool(json['show_scrim'])
          : true,
    );
  }

  AdminAdBanner copyWith({
    String? id,
    String? imageUrl,
    String? linkUrl,
    String? titleAr,
    String? subtitleAr,
    String? badge,
    bool? isActive,
    int? sortOrder,
    String? gradientStart,
    String? gradientEnd,
    String? ctaText,
    String? textColorHex,
    String? badgeColorHex,
    bool? showOverlay,
    bool? showTitle,
    bool? showSubtitle,
    bool? showCta,
    bool? showBadge,
    bool? showScrim,
  }) {
    return AdminAdBanner(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      linkUrl: linkUrl ?? this.linkUrl,
      titleAr: titleAr ?? this.titleAr,
      subtitleAr: subtitleAr ?? this.subtitleAr,
      badge: badge ?? this.badge,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
      gradientStart: gradientStart ?? this.gradientStart,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      ctaText: ctaText ?? this.ctaText,
      textColorHex: textColorHex ?? this.textColorHex,
      badgeColorHex: badgeColorHex ?? this.badgeColorHex,
      showOverlay: showOverlay ?? this.showOverlay,
      showTitle: showTitle ?? this.showTitle,
      showSubtitle: showSubtitle ?? this.showSubtitle,
      showCta: showCta ?? this.showCta,
      showBadge: showBadge ?? this.showBadge,
      showScrim: showScrim ?? this.showScrim,
    );
  }

  Map<String, dynamic> toJson(int fallbackSortOrder) => {
    'id': id,
    'image_url': imageUrl.trim(),
    'link_url': linkUrl.trim(),
    'title_ar': titleAr.trim(),
    'subtitle_ar': subtitleAr.trim(),
    'badge': badge.trim(),
    'is_active': isActive,
    'sort_order': sortOrder > 0 ? sortOrder : fallbackSortOrder,
    'gradient_start': gradientStart.trim(),
    'gradient_end': gradientEnd.trim(),
    'cta_text': ctaText.trim(),
    'text_color': textColorHex.trim(),
    'badge_color': badgeColorHex.trim(),
    'show_overlay': showOverlay,
    'show_title': showTitle,
    'show_subtitle': showSubtitle,
    'show_cta': showCta,
    'show_badge': showBadge,
    'show_scrim': showScrim,
  };
}
