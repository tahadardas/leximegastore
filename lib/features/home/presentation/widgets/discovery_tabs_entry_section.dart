import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../domain/entities/home_discovery_tab_entity.dart';
import '../../domain/entities/home_section_entity.dart';
import 'home_section_header.dart';

class DiscoveryTabsEntrySection extends StatelessWidget {
  final HomeSectionEntity section;
  final ValueChanged<HomeDiscoveryTabEntity> onTabTap;

  const DiscoveryTabsEntrySection({
    super.key,
    required this.section,
    required this.onTabTap,
  });

  Color _parseColor(String colorStr, Color fallback) {
    var hex = colorStr.trim().replaceAll('#', '');
    if (hex.isEmpty) return fallback;
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    if (hex.length == 8) {
      final value = int.tryParse(hex, radix: 16);
      if (value != null) {
        return Color(value);
      }
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final activeTabs = section.tabs.where((t) => t.isActive).toList();
    if (activeTabs.isEmpty) return const SizedBox.shrink();

    // Sort tabs by sortOrder
    activeTabs.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: section.titleAr,
          subtitle: section.subtitleAr,
          showViewAll: false,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 130,
          child: AnimationLimiter(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: activeTabs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final tab = activeTabs[index];
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 350),
                  child: SlideAnimation(
                    horizontalOffset: 40.0,
                    child: FadeInAnimation(
                      child: _TabCircleItem(
                        tab: tab,
                        onTap: () => onTabTap(tab),
                        parseColor: _parseColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _TabCircleItem extends StatelessWidget {
  final HomeDiscoveryTabEntity tab;
  final VoidCallback onTap;
  final Color Function(String, Color) parseColor;

  const _TabCircleItem({
    required this.tab,
    required this.onTap,
    required this.parseColor,
  });

  IconData _getIconData(String key) {
    switch (key) {
      case 'new_arrivals':
        return Icons.fiber_new_rounded;
      case 'best_sellers':
        return Icons.workspace_premium_rounded;
      case 'trending':
        return Icons.trending_up_rounded;
      case 'exclusive_online':
        return Icons.phone_iphone_rounded;
      case 'weekly_offers':
        return Icons.local_offer_rounded;
      case 'clearance':
        return Icons.percent_rounded;
      case 'refurbished':
        return Icons.autorenew_rounded;
      default:
        return Icons.stars_rounded;
    }
  }

  Widget _buildIcon(Color accentColor) {
    if (tab.iconUrl.trim().isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: tab.iconUrl,
        width: 40,
        height: 40,
        fit: BoxFit.contain,
        memCacheWidth: 120,
        maxWidthDiskCache: 240,
        placeholder: (context, url) => const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        errorWidget: (context, url, error) =>
            Icon(_getIconData(tab.iconKey), size: 36, color: accentColor),
      );
    }
    return Icon(_getIconData(tab.iconKey), size: 36, color: accentColor);
  }

  @override
  Widget build(BuildContext context) {
    final bg = parseColor(tab.backgroundColor, const Color(0xFFEAF7FF));
    final accent = parseColor(tab.accentColor, const Color(0xFF3BA7FF));

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: SizedBox(
        width: 104,
        child: Column(
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bg,
                border: Border.all(
                  color: accent.withValues(alpha: 0.28),
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x08000000),
                    offset: Offset(0, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Center(child: _buildIcon(accent)),
            ),
            const SizedBox(height: 6),
            Text(
              tab.titleAr,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: LexiTypography.labelMd.copyWith(
                fontWeight: FontWeight.w800,
                color: LexiColors.textPrimary,
                height: 1.2,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
