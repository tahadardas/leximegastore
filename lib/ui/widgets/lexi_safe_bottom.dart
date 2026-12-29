import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LexiLayout {
  static const double bottomNavMinHeight = 54;
  static const double bottomNavMaxHeight = 68;
  static const double bottomNavContentGap = 12;

  static bool isBottomNavVisible(BuildContext context) {
    try {
      final state = GoRouterState.of(context);
      final path = state.uri.path;
      return path == '/' ||
          path == '/categories' ||
          path == '/deals' ||
          path == '/cart' ||
          path == '/profile' ||
          path == '/wishlist';
    } catch (_) {
      return false;
    }
  }

  static double bottomNavHeight(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(bottomNavMinHeight);
    return scaled.clamp(bottomNavMinHeight, bottomNavMaxHeight).toDouble();
  }

  static double bottomNavReservedHeight(BuildContext context) {
    if (!isBottomNavVisible(context)) {
      return MediaQuery.viewPaddingOf(context).bottom;
    }
    return bottomNavHeight(context) +
        MediaQuery.viewPaddingOf(context).bottom +
        bottomNavContentGap;
  }

  static EdgeInsetsDirectional scrollPadding(
    BuildContext context, {
    double start = 0,
    double top = 0,
    double end = 0,
    double bottom = 0,
  }) {
    return EdgeInsetsDirectional.fromSTEB(
      start,
      top,
      end,
      bottom + bottomNavReservedHeight(context),
    );
  }
}

class LexiSafeBottom extends StatelessWidget {
  final Widget child;
  final bool keyboardAware;
  final Color? backgroundColor;

  const LexiSafeBottom({
    super.key,
    required this.child,
    this.keyboardAware = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context);
    final kb = keyboardAware ? insets.viewInsets.bottom : 0.0;
    final sys = insets.padding.bottom;
    final bottomPadding = kb > sys ? kb : sys;

    return ColoredBox(
      color: backgroundColor ?? Colors.transparent,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: child,
        ),
      ),
    );
  }
}

SnackBar lexiFloatingSnackBar(
  BuildContext context, {
  required Widget content,
  SnackBarAction? action,
  Color? backgroundColor,
  Duration? duration,
}) {
  final bottomPad = MediaQuery.of(context).padding.bottom;
  return SnackBar(
    content: content,
    action: action,
    backgroundColor: backgroundColor,
    duration: duration ?? const Duration(seconds: 4),
    behavior: SnackBarBehavior.floating,
    margin: EdgeInsetsDirectional.fromSTEB(12, 0, 12, 12 + bottomPad),
  );
}
