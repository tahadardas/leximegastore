import 'package:flutter/material.dart';

import '../../core/utils/url_utils.dart';
import '../../design_system/lexi_tokens.dart';
import 'lexi_ui/lexi_skeleton.dart';
import '../../ui/widgets/lexi_image.dart';

class LexiNetworkImage extends StatelessWidget {
  static const int _maxDecodeDimension = 2048;

  final String? imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;
  final Widget? placeholder;
  final Widget? errorWidget;

  const LexiNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = normalizeNullableHttpUrl(imageUrl);
    final fallback = errorWidget ?? _defaultError();
    final loading = placeholder ?? _defaultLoading();

    if (normalized == null) {
      return fallback;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final devicePixelRatio = MediaQuery.devicePixelRatioOf(
          context,
        ).clamp(1.0, 3.0);
        final logicalWidth =
            _finitePositive(width) ??
            (constraints.hasBoundedWidth
                ? _finitePositive(constraints.maxWidth)
                : null);
        final logicalHeight =
            _finitePositive(height) ??
            (constraints.hasBoundedHeight
                ? _finitePositive(constraints.maxHeight)
                : null);

        return LexiImage(
          imageUrl: normalized,
          fit: fit,
          width: width,
          height: height,
          memCacheWidth: _decodeDimension(logicalWidth, devicePixelRatio),
          memCacheHeight: _decodeDimension(logicalHeight, devicePixelRatio),
          alignment: alignment,
          placeholder: loading,
          errorWidget: fallback,
        );
      },
    );
  }

  double? _finitePositive(double? value) {
    if (value == null || !value.isFinite || value <= 0) {
      return null;
    }
    return value;
  }

  int? _decodeDimension(double? logicalSize, double devicePixelRatio) {
    if (logicalSize == null) {
      return null;
    }
    return (logicalSize * devicePixelRatio).ceil().clamp(
      1,
      _maxDecodeDimension,
    );
  }

  Widget _defaultLoading() {
    return const SizedBox.expand(child: LexiSkeleton());
  }

  Widget _defaultError() {
    return const Center(
      child: Icon(Icons.broken_image_outlined, color: LexiColors.neutral400),
    );
  }
}
