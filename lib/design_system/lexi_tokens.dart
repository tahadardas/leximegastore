import 'package:flutter/material.dart';

class LexiColors {
  /// Set by the theme switch before the app rebuilds.
  static bool isDark = false;

  // Brand
  static const Color brandPrimary = Color(0xFFFACB21);
  static const Color brandBlack = Color(0xFF0C0B0A);
  static const Color brandWhite = Color(0xFFFFFFFF);
  static const Color brandAccent = Color(0xFF7C3AED);

  // Status
  static const Color success = Color(0xFF1FAF38);
  static const Color error = Color(0xFFE33538);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF2563EB);

  // Neutrals / surfaces
  static Color get neutral50 => Color(isDark ? 0xFF1C1C1C : 0xFFFAFAFA);
  static Color get neutral100 => Color(isDark ? 0xFF101010 : 0xFFF5F5F5);
  static Color get neutral200 => Color(isDark ? 0xFF2C2C2C : 0xFFEAEAEA);
  static Color get neutral300 => Color(isDark ? 0xFF3A3A3A : 0xFFD8D8D8);
  static Color get neutral400 => Color(isDark ? 0xFF7D7D7D : 0xFF9F9F9F);
  static Color get neutral500 => Color(isDark ? 0xFFA3A3A3 : 0xFF6E6E6E);
  static Color get neutral600 => Color(isDark ? 0xFFBDBDBD : 0xFF555555);
  static Color get neutral700 => Color(isDark ? 0xFFD4D4D4 : 0xFF3D3D3D);
  static Color get neutral800 => Color(isDark ? 0xFFE8E8E8 : 0xFF232323);
  static Color get neutral900 => Color(isDark ? 0xFFF5F5F5 : 0xFF111111);

  // Dark Mode Neutrals
  static const Color darkBackground = Color(0xFF090909);
  static const Color darkSurface = Color(0xFF151515);
  static const Color darkBorder = Color(0xFF292524);

  // Semantic text/surface aliases
  static Color get background => neutral100;
  static Color get surface => isDark ? const Color(0xFF181818) : brandWhite;
  static Color get surfaceAlt => neutral50;
  static Color get borderSubtle => neutral200;
  static Color get borderStrong => neutral300;
  static Color get textPrimary => neutral900;
  static Color get textSecondary => neutral600;
  static Color get textMuted => neutral500;

  // Aliases for compatibility
  static Color get brandGrey => neutral500;
  static const Color brandSecondary = warning;
  static const Color discountRed = error;
  static const Color primaryYellow = brandPrimary;
  static const Color darkBlack = brandBlack;
  static const Color white = brandWhite;
  static Color get gray50 => neutral50;
  static Color get gray100 => neutral100;
  static Color get gray200 => neutral200;
  static Color get gray300 => neutral300;
  static Color get gray500 => neutral500;
  static Color get gray700 => neutral700;
  static Color get gray900 => neutral900;
  static const Color successGreen = success;
  static const Color primaryPurple = brandAccent;
}

class LexiSpacing {
  // 8pt grid
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;
  static const double s48 = 48.0;

  // Compatibility aliases
  static const double xs = s4;
  static const double sm = s8;
  static const double md = s16;
  static const double lg = s24;
  static const double xl = s32;
  static const double xxl = s40;
}

class LexiRadius {
  // Core
  static const double card = 16.0;
  static const double button = 14.0;
  static const double sheet = 24.0;
  static const double full = 999.0;

  // Compatibility aliases
  static const double sm = 12.0;
  static const double md = button;
  static const double lg = card;
  static const double xl = sheet;
  static const double bottomSheet = sheet;
}

class LexiShadows {
  static const List<BoxShadow> cardLow = [
    BoxShadow(
      color: Color(0x12000000),
      offset: Offset(0, 4),
      blurRadius: 14,
      spreadRadius: -6,
    ),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x17000000),
      offset: Offset(0, 8),
      blurRadius: 20,
      spreadRadius: -8,
    ),
  ];

  static const List<BoxShadow> elevation = [
    BoxShadow(
      color: Color(0x1F000000),
      offset: Offset(0, 12),
      blurRadius: 24,
      spreadRadius: -10,
    ),
  ];

  // Compatibility aliases
  static const List<BoxShadow> sm = cardLow;
  static const List<BoxShadow> md = card;
  static const List<BoxShadow> lg = elevation;
  static const List<BoxShadow> cta = [
    BoxShadow(
      color: Color(0x52FACB21),
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -10,
    ),
  ];
}

class LexiDurations {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 320);
}

class LexiIconSizes {
  static const double sm = 16.0;
  static const double md = 20.0;
  static const double lg = 24.0;
  static const double xl = 28.0;
}

class LexiTouchTargets {
  static const double min = 48.0;
  static const double comfortable = 52.0;
}
