import 'package:flutter/material.dart';

import '../../design_system/lexi_tokens.dart';
import 'product_card.dart';

class ProductCardSkeleton extends StatefulWidget {
  final ProductCardDensity density;

  const ProductCardSkeleton({
    super.key,
    this.density = ProductCardDensity.compact,
  });

  @override
  State<ProductCardSkeleton> createState() => _ProductCardSkeletonState();
}

class _ProductCardSkeletonState extends State<ProductCardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMini =
        widget.density == ProductCardDensity.mini ||
        widget.density == ProductCardDensity.ultraCompact;
    final isComfortable = widget.density == ProductCardDensity.comfortable;
    final imageFlex = isComfortable ? 5 : 4;
    final bodyFlex = isComfortable ? 6 : 5;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            color: LexiColors.surface,
            borderRadius: BorderRadius.circular(LexiRadius.card),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(LexiRadius.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: imageFlex,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: _ShimmerBlock(progress: _controller.value),
                      ),
                      PositionedDirectional(
                        end: LexiSpacing.s8,
                        bottom: LexiSpacing.s8,
                        child: _ShimmerBlock(
                          progress: _controller.value,
                          height: 24,
                          width: 52,
                          borderRadius: LexiRadius.full,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: bodyFlex,
                  child: Padding(
                    padding: EdgeInsets.all(
                      isMini ? LexiSpacing.s8 : LexiSpacing.s12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ShimmerBlock(
                          progress: _controller.value,
                          height: 18,
                          width: 54,
                          borderRadius: LexiRadius.full,
                        ),
                        const SizedBox(height: LexiSpacing.s8),
                        _ShimmerBlock(
                          progress: _controller.value,
                          height: isMini ? 12 : 14,
                          width: double.infinity,
                        ),
                        SizedBox(
                          height: isMini ? LexiSpacing.s4 : LexiSpacing.s8,
                        ),
                        _ShimmerBlock(
                          progress: _controller.value,
                          height: 12,
                          width: 120,
                        ),
                        const Spacer(),
                        _ShimmerBlock(
                          progress: _controller.value,
                          height: isMini ? 38 : 42,
                          width: double.infinity,
                          borderRadius: LexiRadius.sm,
                        ),
                        const SizedBox(height: LexiSpacing.s8),
                        Row(
                          children: [
                            Expanded(
                              child: _ShimmerBlock(
                                progress: _controller.value,
                                height: isMini ? 38 : 42,
                                width: double.infinity,
                                borderRadius: LexiRadius.sm,
                              ),
                            ),
                            const SizedBox(width: LexiSpacing.s8),
                            Expanded(
                              child: _ShimmerBlock(
                                progress: _controller.value,
                                height: isMini ? 38 : 42,
                                width: double.infinity,
                                borderRadius: LexiRadius.sm,
                              ),
                            ),
                            const SizedBox(width: LexiSpacing.s8),
                            Expanded(
                              child: _ShimmerBlock(
                                progress: _controller.value,
                                height: isMini ? 38 : 42,
                                width: double.infinity,
                                borderRadius: LexiRadius.sm,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ShimmerBlock extends StatelessWidget {
  final double progress;
  final double? height;
  final double? width;
  final double borderRadius;

  const _ShimmerBlock({
    required this.progress,
    this.height,
    this.width,
    this.borderRadius = LexiRadius.md,
  });

  @override
  Widget build(BuildContext context) {
    final begin = -1.2 + (progress * 2.4);
    final end = begin + 0.8;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: AlignmentDirectional(begin, 0),
          end: AlignmentDirectional(end, 0),
          colors: [
            LexiColors.neutral200,
            LexiColors.neutral100,
            LexiColors.neutral200,
          ],
          stops: const [0.2, 0.5, 0.8],
        ),
      ),
    );
  }
}
