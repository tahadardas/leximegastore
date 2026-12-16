import '../../../../l10n/l10n_global.dart';

class CategoriesStripSettings {
  final bool enabled;
  final bool autoScrollEnabled;
  final String backgroundColor;
  final String titleColor;
  final String cardBackgroundColor;
  final String cardBorderColor;
  final String circleBackgroundColor;
  final String textColor;
  final String accentColor;
  final String titleAr;

  const CategoriesStripSettings({
    required this.enabled,
    required this.autoScrollEnabled,
    required this.backgroundColor,
    required this.titleColor,
    required this.cardBackgroundColor,
    required this.cardBorderColor,
    required this.circleBackgroundColor,
    required this.textColor,
    required this.accentColor,
    required this.titleAr,
  });

  factory CategoriesStripSettings.fromJson(Map<String, dynamic> json) {
    return CategoriesStripSettings(
      enabled: json['enabled'] as bool? ?? true,
      autoScrollEnabled: json['auto_scroll_enabled'] as bool? ?? false,
      backgroundColor: json['background_color'] as String? ?? 'FFFFFFFF',
      titleColor: json['title_color'] as String? ?? 'FF111827',
      cardBackgroundColor:
          json['card_background_color'] as String? ?? 'FFFFFFFF',
      cardBorderColor: json['card_border_color'] as String? ?? 'FFE5E7EB',
      circleBackgroundColor:
          json['circle_background_color'] as String? ?? 'FFF8FAFC',
      textColor: json['text_color'] as String? ?? 'FF111827',
      accentColor: json['accent_color'] as String? ?? 'FFFFC107',
      titleAr: json['title_ar'] as String? ?? appL10n.shopByCategory,
    );
  }
}
