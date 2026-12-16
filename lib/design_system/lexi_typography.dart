import 'package:flutter/material.dart';
import 'lexi_tokens.dart';

class LexiTypography {
  static const String fontFamily = 'Cairo';

  static TextStyle get h1 => TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: LexiColors.textPrimary,
    height: 1.35,
  );
  static TextStyle get h2 => TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: LexiColors.textPrimary,
    height: 1.35,
  );
  static TextStyle get h3 => TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: LexiColors.textPrimary,
    height: 1.35,
  );
  static TextStyle get h4 => h3;

  static TextStyle get bodyLg => TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: LexiColors.neutral800,
    height: 1.35,
  );
  static TextStyle get bodyMd => TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: LexiColors.neutral600,
    height: 1.35,
  );
  static TextStyle get bodySm => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: LexiColors.neutral500,
    height: 1.4,
  );
  static TextStyle get body => bodyMd;
  static TextStyle get bodySmall => bodySm;

  static TextStyle get labelLg => TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: LexiColors.textPrimary,
    height: 1.35,
  );
  static TextStyle get labelMd => TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: LexiColors.textPrimary,
    height: 1.35,
  );
  static TextStyle get labelSm => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: LexiColors.neutral500,
    height: 1.35,
  );
  static TextStyle get bodyBold => labelMd;
  static TextStyle get bodySmallBold => labelSm;

  static TextStyle get priceLg => TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: LexiColors.textPrimary,
    height: 1.35,
  );
  static TextStyle get priceMd => TextStyle(
    fontFamily: fontFamily,
    fontSize: 16.5,
    fontWeight: FontWeight.w800,
    color: LexiColors.textPrimary,
    height: 1.35,
  );
  static TextStyle get titleLarge => h2;
  static TextStyle get titleMedium => h3;
  static TextStyle get caption => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: LexiColors.neutral500,
    height: 1.35,
  );
  static TextStyle get button => TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: LexiColors.textPrimary,
    height: 1.35,
  );

  static TextStyle get priceStyle => priceLg;

  // Aliases
  static TextStyle get title => h3;
}
