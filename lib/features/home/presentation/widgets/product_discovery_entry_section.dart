import '../../../../l10n/l10n_global.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../domain/entities/home_discovery_tab_entity.dart';
import '../../domain/entities/home_section_entity.dart';

class ProductDiscoveryEntrySection extends StatelessWidget {
  final HomeSectionEntity? section;
  final ValueChanged<HomeDiscoveryTabEntity> onTabTap;

  const ProductDiscoveryEntrySection({
    super.key,
    this.section,
    required this.onTabTap,
  });

  static List<HomeDiscoveryTabEntity> get fallbackDiscoveryTabs => [
    HomeDiscoveryTabEntity(
      id: 1,
      key: 'new_arrivals',
      titleAr: appL10n.homeNewArrivals,
      source: 'auto_new_arrivals',
      iconKey: 'new_arrivals',
      sortOrder: 1,
    ),
    HomeDiscoveryTabEntity(
      id: 2,
      key: 'best_sellers',
      titleAr: appL10n.bestSellers,
      source: 'manual_products',
      iconKey: 'best_sellers',
      sortOrder: 2,
    ),
    HomeDiscoveryTabEntity(
      id: 3,
      key: 'trending',
      titleAr: appL10n.badgeTrendingNow,
      source: 'manual_products',
      iconKey: 'trending',
      sortOrder: 3,
    ),
    HomeDiscoveryTabEntity(
      id: 4,
      key: 'exclusive_online',
      titleAr: appL10n.onlineExclusive,
      source: 'manual_products',
      iconKey: 'exclusive_online',
      sortOrder: 4,
    ),
    HomeDiscoveryTabEntity(
      id: 5,
      key: 'weekly_offers',
      titleAr: appL10n.weeklyDeals,
      source: 'manual_products',
      iconKey: 'weekly_offers',
      sortOrder: 5,
    ),
    HomeDiscoveryTabEntity(
      id: 6,
      key: 'clearance',
      titleAr: appL10n.clearance,
      source: 'manual_products',
      iconKey: 'clearance',
      sortOrder: 6,
    ),
    HomeDiscoveryTabEntity(
      id: 7,
      key: 'refurbished',
      titleAr: appL10n.refurbished,
      source: 'manual_products',
      iconKey: 'refurbished',
      sortOrder: 7,
    ),
  ];

  static HomeSectionEntity get fallbackSection => HomeSectionEntity(
    id: 100,
    titleAr: appL10n.discoverOurTopPicks,
    subtitleAr: '',
    type: 'product_discovery_tabs',
    layout: 'circle_navigation_tabs',
    sortOrder: 5,
    items: [],
    tabs: fallbackDiscoveryTabs,
  );

  @override
  Widget build(BuildContext context) {
    final effectiveSection = section ?? fallbackSection;
    final sourceTabs = effectiveSection.tabs.isEmpty
        ? fallbackDiscoveryTabs
        : effectiveSection.tabs;
    final tabs = [...sourceTabs]
      ..removeWhere((tab) => !tab.isActive || tab.titleAr.trim().isEmpty)
      ..sort((a, b) {
        final order = a.sortOrder.compareTo(b.sortOrder);
        if (order != 0) {
          return order;
        }
        return a.id.compareTo(b.id);
      });

    if (tabs.isEmpty) {
      return const SizedBox.shrink();
    }

    final title = effectiveSection.titleAr.trim().isEmpty
        ? fallbackSection.titleAr
        : effectiveSection.titleAr.trim();
    final subtitle = effectiveSection.subtitleAr.trim().isEmpty
        ? fallbackSection.subtitleAr
        : effectiveSection.subtitleAr.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DiscoveryHeader(title: title, subtitle: subtitle),
        const SizedBox(height: LexiSpacing.s8),
        Directionality(
          textDirection: Directionality.of(context),
          child: SizedBox(
            height: 94,
            child: AnimationLimiter(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: LexiSpacing.s4,
                ),
                itemCount: tabs.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final tab = tabs[index];
                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 320),
                    child: SlideAnimation(
                      horizontalOffset: 32,
                      child: FadeInAnimation(
                        child: _DiscoveryCircleButton(
                          tab: tab,
                          onTap: () => onTabTap(tab),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DiscoveryHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _DiscoveryHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: LexiSpacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LexiTypography.h3.copyWith(
              color: LexiColors.textPrimary,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LexiTypography.caption.copyWith(
                color: LexiColors.neutral600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DiscoveryCircleButton extends StatelessWidget {
  final HomeDiscoveryTabEntity tab;
  final VoidCallback onTap;

  const _DiscoveryCircleButton({required this.tab, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final background = _parseColor(
      tab.backgroundColor,
      _fallbackBackgroundFor(tab.key),
    );
    final accent = _parseColor(tab.accentColor, _fallbackAccentFor(tab.key));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(LexiRadius.full),
        onTap: onTap,
        child: SizedBox(
          width: 92,
          child: Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // The server sends pale tints; in the dark they would glare.
              color: LexiColors.isDark
                  ? Color.alphaBlend(
                      accent.withValues(alpha: 0.18),
                      LexiColors.surface,
                    )
                  : background,
              shape: BoxShape.circle,
              border: Border.all(
                color: accent.withValues(alpha: 0.22),
                width: 1.0,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Admin icons are usually black line art.
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: LexiColors.isDark ? Colors.white70 : null,
                      shape: BoxShape.circle,
                    ),
                    child: _DiscoveryIcon(tab: tab, accent: accent),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    height: 28,
                    child: Text(
                      tab.titleAr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      textDirection: Directionality.of(context),
                      style: LexiTypography.labelMd.copyWith(
                        color: LexiColors.textPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        height: 1.08,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _parseColor(String raw, Color fallback) {
    var hex = raw.trim().replaceAll('#', '');
    if (hex.isEmpty) {
      return fallback;
    }
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    if (hex.length != 8) {
      return fallback;
    }
    final parsed = int.tryParse(hex, radix: 16);
    return parsed == null ? fallback : Color(parsed);
  }

  Color _fallbackBackgroundFor(String rawKey) {
    switch (rawKey.trim().toLowerCase()) {
      case 'new_arrivals':
        return const Color(0xFFF4FAFF);
      case 'best_sellers':
        return const Color(0xFFFFF8E5);
      case 'trending':
      case 'trending_now':
        return LexiColors.neutral50;
      case 'exclusive_online':
      case 'exclusive':
        return LexiColors.neutral50;
      case 'weekly_offers':
      case 'offers':
        return LexiColors.neutral50;
      case 'clearance':
        return const Color(0xFFFFF8E5);
      case 'refurbished':
        return LexiColors.neutral50;
      default:
        return LexiColors.neutral50;
    }
  }

  Color _fallbackAccentFor(String rawKey) {
    switch (rawKey.trim().toLowerCase()) {
      case 'best_sellers':
        return const Color(0xFFF6A800); // Lexi yellow
      case 'new_arrivals':
      case 'trending':
      case 'trending_now':
      case 'exclusive_online':
      case 'exclusive':
      case 'weekly_offers':
      case 'offers':
      case 'clearance':
      case 'refurbished':
        return const Color(0xFF3D3D3D); // Dark grey
      default:
        return LexiColors.brandPrimary;
    }
  }
}

class _DiscoveryIcon extends StatelessWidget {
  final HomeDiscoveryTabEntity tab;
  final Color accent;

  const _DiscoveryIcon({required this.tab, required this.accent});

  @override
  Widget build(BuildContext context) {
    if (tab.iconUrl.trim().isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: tab.iconUrl.trim(),
        width: 34,
        height: 34,
        fit: BoxFit.contain,
        memCacheWidth: 102,
        maxWidthDiskCache: 204,
        errorWidget: (_, _, _) =>
            Icon(_iconFor(tab.iconKey), size: 34, color: accent),
      );
    }

    return Icon(_iconFor(tab.iconKey), size: 34, color: accent);
  }

  IconData _iconFor(String rawKey) {
    switch (rawKey.trim().toLowerCase()) {
      case 'new_arrivals':
      case 'new':
        return Icons.fiber_new_rounded;
      case 'best_sellers':
        return Icons.thumb_up_alt_outlined;
      case 'trending':
      case 'trending_now':
        return Icons.trending_up_rounded;
      case 'exclusive_online':
      case 'exclusive':
        return Icons.touch_app_outlined;
      case 'weekly_offers':
      case 'offers':
        return Icons.local_offer_rounded;
      case 'clearance':
        return Icons.percent_rounded;
      case 'refurbished':
        return Icons.autorenew_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }
}
