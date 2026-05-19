import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/utils/color_swatch_mapper.dart';

void main() {
  group('ColorSwatchMapper', () {
    test('maps Arabic and English color aliases', () {
      expect(ColorSwatchMapper.map('أحمر'), const Color(0xFFFF0000));
      expect(ColorSwatchMapper.map('كحلي'), const Color(0xFF000080));
      expect(ColorSwatchMapper.map('rose gold'), const Color(0xFFFFB6C1));
      expect(ColorSwatchMapper.map('زيتي غامق'), const Color(0xFF556B2F));
      expect(ColorSwatchMapper.map('بيبي بلو'), const Color(0xFFADD8E6));
    });

    test('maps labels that include the attribute name', () {
      expect(ColorSwatchMapper.map('اللون: عنابي'), const Color(0xFF800000));
      expect(
        ColorSwatchMapper.map('Color - mint green'),
        const Color(0xFF98FF98),
      );
    });

    test('maps mojibake Arabic aliases after normalization', () {
      final corrupted = latin1.decode(utf8.encode('أزرق ملكي'));

      expect(ColorSwatchMapper.map(corrupted), const Color(0xFF4169E1));
    });

    test('maps hex and rgb literals', () {
      expect(ColorSwatchMapper.map('#abc'), const Color(0xFFAABBCC));
      expect(ColorSwatchMapper.map('0xFF112233'), const Color(0xFF112233));
      expect(ColorSwatchMapper.map('rgb(12, 34, 56)'), const Color(0xFF0C2238));
    });
  });
}
