import '../../../../l10n/l10n.dart';
import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/lexi_ui/lexi_skeleton.dart';
import '../../domain/entities/brand_entity.dart';
import '../../../home/presentation/widgets/home_section_header.dart';

class BrandRailSection extends StatefulWidget {
  final List<BrandEntity> brands;
  final ValueChanged<BrandEntity> onBrandTap;

  const BrandRailSection({
    super.key,
    required this.brands,
    required this.onBrandTap,
  });

  @override
  State<BrandRailSection> createState() => _BrandRailSectionState();
}

class _BrandRailSectionState extends State<BrandRailSection>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final Ticker _ticker;
  double _lastElapsedSeconds = 0.0;
  double _currentOffset = 0.0;
  bool _isHoveredOrTouched = false;
  bool _isUserInteracting = false;
  bool _isInternalScroll = false;
  Timer? _resumeTimer;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    _ticker = createTicker((elapsed) {
      if (!mounted || !_scrollController.hasClients) return;

      final double elapsedSeconds =
          elapsed.inMicroseconds / Duration.microsecondsPerSecond;
      final double delta = elapsedSeconds - _lastElapsedSeconds;
      _lastElapsedSeconds = elapsedSeconds;

      // Pause autoscrolling if the user is interacting or hovering/touching the widget
      if (_isHoveredOrTouched || _isUserInteracting) return;

      const double speed = 32.0;
      _currentOffset -= delta * speed;

      final double loopWidth = widget.brands.length * 116.0;
      if (loopWidth > 0) {
        final double minOffset = loopWidth * 5;
        final double maxOffset = loopWidth * 6;
        if (_currentOffset < minOffset || _currentOffset >= maxOffset) {
          _currentOffset = minOffset + (_currentOffset % loopWidth);
        }

        _isInternalScroll = true;
        try {
          _scrollController.jumpTo(_currentOffset);
        } finally {
          _isInternalScroll = false;
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final double loopWidth = widget.brands.length * 104.0;
      _currentOffset = loopWidth * 5; // Start in the middle of repeated list
      if (_scrollController.hasClients) {
        _isInternalScroll = true;
        try {
          _scrollController.jumpTo(_currentOffset);
        } finally {
          _isInternalScroll = false;
        }
      }
      _ticker.start();
    });
  }

  void _onScrollNotification(ScrollNotification notification) {
    // Ignore internal scrolls to avoid recursive loops
    if (_isInternalScroll) return;

    if (notification is ScrollStartNotification) {
      _resumeTimer?.cancel();
      _isUserInteracting = true;
    } else if (notification is ScrollUpdateNotification) {
      _currentOffset = notification.metrics.pixels;
    } else if (notification is ScrollEndNotification) {
      _resumeTimer?.cancel();
      final double currentScroll = notification.metrics.pixels;
      final double loopWidth = widget.brands.length * 116.0;
      if (loopWidth > 0) {
        final double baseOffset = loopWidth * 5;
        final double offsetInLoop = currentScroll % loopWidth;
        final double wrappedOffset = baseOffset + offsetInLoop;

        _isInternalScroll = true;
        try {
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(wrappedOffset);
          }
        } finally {
          _isInternalScroll = false;
        }
        _currentOffset = wrappedOffset;
      }
      _resumeTimer = Timer(const Duration(seconds: 2), () {
        _isUserInteracting = false;
      });
    }
  }

  @override
  void dispose() {
    _resumeTimer?.cancel();
    _ticker.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.brands.isEmpty) return const SizedBox.shrink();

    // Repeat the brands list to ensure a seamless infinite scrolling loop marquee.
    const double itemWidth = 116.0;
    const double minWidthNeeded = 1200.0;
    // Repeat it at least 15 times to give the user plenty of scroll room in both directions
    final int repeatCount =
        (minWidthNeeded / (widget.brands.length * itemWidth)).ceil().clamp(
          15,
          30,
        );

    final List<BrandEntity> displayBrands = [];
    for (int i = 0; i < repeatCount; i++) {
      displayBrands.addAll(widget.brands);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(title: context.l10n.shopByBrand, showViewAll: false),
        const SizedBox(height: 8),
        MouseRegion(
          onEnter: (_) => _isHoveredOrTouched = true,
          onExit: (_) => _isHoveredOrTouched = false,
          child: Listener(
            onPointerDown: (_) => _isHoveredOrTouched = true,
            onPointerUp: (_) => _isHoveredOrTouched = false,
            onPointerCancel: (_) => _isHoveredOrTouched = false,
            child: SizedBox(
              height: 68,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  _onScrollNotification(notification);
                  return false;
                },
                child: AnimationLimiter(
                  child: ListView.separated(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    scrollDirection: Axis.horizontal,
                    reverse: false,
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: LexiSpacing.s4,
                    ),
                    itemBuilder: (context, index) {
                      final brand = displayBrands[index];
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 360),
                        child: SlideAnimation(
                          horizontalOffset: 36.0,
                          child: FadeInAnimation(
                            child: _BrandCard(
                              brand: brand,
                              onTap: () => widget.onBrandTap(brand),
                            ),
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemCount: displayBrands.length,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BrandCard extends StatelessWidget {
  final BrandEntity brand;
  final VoidCallback onTap;

  const _BrandCard({required this.brand, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasLogo = brand.logoUrl.trim().isNotEmpty;
    final String imageUrl;
    if (hasLogo) {
      if (brand.logoUrlVersioned != null &&
          brand.logoUrlVersioned!.isNotEmpty) {
        imageUrl = brand.logoUrlVersioned!;
      } else if (brand.logoVersion != null) {
        final separator = brand.logoUrl.contains('?') ? '&' : '?';
        imageUrl = '${brand.logoUrl}${separator}v=${brand.logoVersion}';
      } else if (brand.updatedAt != null) {
        final separator = brand.logoUrl.contains('?') ? '&' : '?';
        imageUrl =
            '${brand.logoUrl}${separator}v=${brand.updatedAt!.millisecondsSinceEpoch}';
      } else {
        imageUrl = brand.logoUrl;
      }
    } else {
      imageUrl = '';
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(
          6,
        ), // Sleeker, less rounded corner matching user image
        child: Container(
          width: 104,
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: LexiColors.surface,
            borderRadius: BorderRadius.circular(LexiRadius.button),
            border: Border.all(
              color: LexiColors.neutral200.withValues(alpha: 0.9),
              width: 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x04000000),
                offset: Offset(0, 1),
                blurRadius: 4,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: hasLogo
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(LexiRadius.sm),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    memCacheWidth: 200,
                    maxWidthDiskCache: 400,
                    placeholder: (context, url) => const _BrandLogoSkeleton(),
                    errorWidget: (context, url, error) =>
                        _BrandNameFallback(name: brand.name),
                  ),
                )
              : _BrandNameFallback(name: brand.name),
        ),
      ),
    );
  }
}

class _BrandLogoSkeleton extends StatelessWidget {
  const _BrandLogoSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: LexiSkeleton(width: 80, height: 32, borderRadius: 4),
    );
  }
}

class _BrandNameFallback extends StatelessWidget {
  final String name;

  const _BrandNameFallback({required this.name});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: LexiTypography.labelMd.copyWith(
          fontWeight: FontWeight.w800,
          color: LexiColors.textPrimary,
          fontSize: 11,
        ),
      ),
    );
  }
}

class BrandRailSkeleton extends StatelessWidget {
  const BrandRailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: const [LexiSkeleton(width: 140, height: 16)],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 68,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemBuilder: (context, index) {
              return Container(
                width: 104,
                height: 60,
                decoration: BoxDecoration(
                  color: LexiColors.surface,
                  borderRadius: BorderRadius.circular(LexiRadius.button),
                  border: Border.all(color: LexiColors.neutral200),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(LexiRadius.button),
                  child: const LexiSkeleton(),
                ),
              );
            },
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemCount: 4,
          ),
        ),
      ],
    );
  }
}
