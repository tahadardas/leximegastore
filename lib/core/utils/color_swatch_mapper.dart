import 'package:flutter/material.dart';

import 'text_normalizer.dart';

class ColorSwatchMapper {
  static Color? map(String rawName) {
    final literalColor = _parseColorLiteral(rawName);
    if (literalColor != null) {
      return literalColor;
    }

    final normalized = _normalize(rawName);
    if (normalized.isEmpty) {
      return null;
    }

    final normalizedLiteralColor = _parseColorLiteral(normalized);
    if (normalizedLiteralColor != null) {
      return normalizedLiteralColor;
    }

    for (final entry in _aliases) {
      for (final alias in entry.aliases) {
        if (normalized == _normalize(alias)) {
          return entry.color;
        }
      }
    }

    Color? bestMatch;
    var bestMatchLength = 0;
    for (final entry in _aliases) {
      for (final alias in entry.aliases) {
        final normalizedAlias = _normalize(alias);
        if (_matchesAlias(normalized, normalizedAlias) &&
            normalizedAlias.length > bestMatchLength) {
          bestMatch = entry.color;
          bestMatchLength = normalizedAlias.length;
        }
      }
    }

    return bestMatch;
  }

  static Color? _parseColorLiteral(String rawName) {
    final value = rawName.trim().toLowerCase();
    if (value.isEmpty) {
      return null;
    }

    final hexMatch = RegExp(
      r'(?:#|0x)?([0-9a-f]{8}|[0-9a-f]{6}|[0-9a-f]{3})',
    ).firstMatch(value);
    if (hexMatch != null) {
      try {
        var hex = hexMatch.group(1)!;
        if (hex.length == 3) {
          hex = hex.split('').map((char) => '$char$char').join();
        }
        if (hex.length == 6) {
          return Color(int.parse('FF$hex', radix: 16));
        }
        if (hex.length == 8) {
          return Color(int.parse(hex, radix: 16));
        }
      } catch (_) {
        return null;
      }
    }

    final rgbMatch = RegExp(
      r'rgba?\s*\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})',
    ).firstMatch(value);
    if (rgbMatch == null) {
      return null;
    }

    int channel(int index) {
      final parsed = int.tryParse(rgbMatch.group(index) ?? '') ?? 0;
      return parsed.clamp(0, 255);
    }

    return Color.fromARGB(255, channel(1), channel(2), channel(3));
  }

  static bool _matchesAlias(String normalizedValue, String normalizedAlias) {
    if (normalizedAlias.isEmpty) {
      return false;
    }

    if (normalizedValue == normalizedAlias) {
      return true;
    }

    return ' $normalizedValue '.contains(' $normalizedAlias ');
  }

  static String _normalize(String rawValue) {
    var value = TextNormalizer.normalize(rawValue).trim().toLowerCase();
    if (value.isEmpty) {
      return '';
    }

    value = value
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll(RegExp(r'\bcolou?r\b'), ' ')
        .replaceAll(RegExp(r'\bshade\b'), ' ')
        .replaceAll(RegExp(r'\bswatch\b'), ' ')
        .replaceAll('اللون', ' ')
        .replaceAll('لون', ' ')
        .replaceAll(RegExp(r'[^0-9a-z\u0600-\u06FF#]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return value;
  }

  static const List<_ColorAlias> _aliases = <_ColorAlias>[
    _ColorAlias(Color(0xFF000000), <String>[
      'black',
      'jet black',
      'charcoal black',
      'off black',
      'blk',
      'اسود',
      'أسود',
      'اسود فحمي',
      'فحمي',
      'فحمه',
    ]),
    _ColorAlias(Color(0xFFFFFFFF), <String>[
      'white',
      'pure white',
      'snow',
      'wht',
      'ابيض',
      'أبيض',
      'ناصع البياض',
    ]),
    _ColorAlias(Color(0xFFF8F4E8), <String>[
      'off white',
      'off-white',
      'warm white',
      'winter white',
      'عاجي فاتح',
      'ابيض سكري',
      'ابيض مائل للبيج',
      'اوف وايت',
      'اوفويت',
    ]),
    _ColorAlias(Color(0xFFFFFDD0), <String>[
      'cream',
      'creamy',
      'كريمي',
      'كريم',
      'سكري',
      'قشدي',
    ]),
    _ColorAlias(Color(0xFFFFFFF0), <String>['ivory', 'عاجي', 'سن الفيل']),
    _ColorAlias(Color(0xFFF5F5DC), <String>['beige', 'بيج', 'باج', 'بيچ']),
    _ColorAlias(Color(0xFFEAD8AB), <String>[
      'sand',
      'sandy',
      'رمل',
      'رملي',
      'رملي فاتح',
    ]),
    _ColorAlias(Color(0xFFC19A6B), <String>[
      'camel',
      'honey',
      'honey brown',
      'جملي',
      'عسلي',
      'عسل',
      'بني عسلي',
      'كاميل',
      'كراميل غامق',
    ]),
    _ColorAlias(Color(0xFFD2B48C), <String>[
      'tan',
      'تان',
      'اسمر فاتح',
      'بني فاتح',
    ]),
    _ColorAlias(Color(0xFFC2B280), <String>['khaki', 'كاكي', 'خاكي']),
    _ColorAlias(Color(0xFFB8A99A), <String>[
      'taupe',
      'توب',
      'تاوب',
      'رمادي بيج',
    ]),
    _ColorAlias(Color(0xFFE3BC9A), <String>['nude', 'نيود', 'لحمي', 'جلدي']),
    _ColorAlias(Color(0xFFFFD700), <String>['gold', 'golden', 'ذهبي', 'دهبي']),
    _ColorAlias(Color(0xFFFFE5B4), <String>[
      'champagne',
      'شامبانيا',
      'شمبانيا',
      'ذهبي فاتح',
    ]),
    _ColorAlias(Color(0xFFFFB6C1), <String>[
      'rose gold',
      'روز جولد',
      'روز غولد',
      'ذهبي وردي',
    ]),
    _ColorAlias(Color(0xFFC0C0C0), <String>['silver', 'فضي', 'فضه', 'سلفر']),
    _ColorAlias(Color(0xFFB87333), <String>['copper', 'نحاسي', 'نحاس']),
    _ColorAlias(Color(0xFFCD7F32), <String>['bronze', 'برونز', 'برونزي']),
    _ColorAlias(Color(0xFF808080), <String>[
      'gray',
      'grey',
      'medium gray',
      'medium grey',
      'gry',
      'رمادي',
      'رصاصي',
      'سكني',
    ]),
    _ColorAlias(Color(0xFFD3D3D3), <String>[
      'light gray',
      'light grey',
      'silver gray',
      'رمادي فاتح',
      'رصاصي فاتح',
      'سكني فاتح',
    ]),
    _ColorAlias(Color(0xFF424242), <String>[
      'dark gray',
      'dark grey',
      'charcoal',
      'charcoal gray',
      'رمادي غامق',
      'رصاصي غامق',
      'فحمي رمادي',
    ]),
    _ColorAlias(Color(0xFF708090), <String>[
      'slate',
      'slate gray',
      'slate grey',
      'رصاصي مزرق',
    ]),
    _ColorAlias(Color(0xFFFF0000), <String>[
      'red',
      'true red',
      'bright red',
      'احمر',
      'أحمر',
    ]),
    _ColorAlias(Color(0xFFB22222), <String>[
      'dark red',
      'firebrick',
      'brick red',
      'احمر غامق',
      'احمر طوبي',
      'طوبي',
    ]),
    _ColorAlias(Color(0xFFDC143C), <String>[
      'crimson',
      'scarlet',
      'ruby',
      'cherry',
      'قرمزي',
      'ياقوتي',
      'كرزي',
    ]),
    _ColorAlias(Color(0xFF800000), <String>[
      'maroon',
      'burgundy',
      'wine',
      'bordeaux',
      'ميرون',
      'عنابي',
      'نبيذي',
      'خمري',
      'برغندي',
    ]),
    _ColorAlias(Color(0xFFEC5800), <String>[
      'burnt orange',
      'rust',
      'rusty',
      'terracotta',
      'صدئي',
      'نحاسي محروق',
      'تراكوتا',
      'قرميدي',
    ]),
    _ColorAlias(Color(0xFFFFA500), <String>[
      'orange',
      'bright orange',
      'برتقالي',
      'اورنج',
      'أورنج',
    ]),
    _ColorAlias(Color(0xFFFF8C00), <String>[
      'dark orange',
      'deep orange',
      'برتقالي غامق',
    ]),
    _ColorAlias(Color(0xFFFF7F50), <String>['coral', 'مرجاني']),
    _ColorAlias(Color(0xFFFA8072), <String>['salmon', 'سلموني', 'سالمون']),
    _ColorAlias(Color(0xFFFFCBA4), <String>[
      'peach',
      'peachy',
      'خوخي',
      'دراقي',
    ]),
    _ColorAlias(Color(0xFFFFB347), <String>['apricot', 'مشمشي']),
    _ColorAlias(Color(0xFFFFE135), <String>['banana', 'banana yellow', 'موزي']),
    _ColorAlias(Color(0xFFFFFF00), <String>[
      'yellow',
      'bright yellow',
      'اصفر',
      'أصفر',
    ]),
    _ColorAlias(Color(0xFFFFDB58), <String>[
      'mustard',
      'mustard yellow',
      'خردلي',
      'اصفر خردلي',
    ]),
    _ColorAlias(Color(0xFFFFFFE0), <String>[
      'light yellow',
      'pale yellow',
      'اصفر فاتح',
    ]),
    _ColorAlias(Color(0xFF808000), <String>[
      'olive',
      'olive green',
      'زيتي',
      'اخضر زيتي',
    ]),
    _ColorAlias(Color(0xFF556B2F), <String>[
      'dark olive',
      'dark olive green',
      'زيتي غامق',
    ]),
    _ColorAlias(Color(0xFF008000), <String>[
      'green',
      'true green',
      'اخضر',
      'أخضر',
    ]),
    _ColorAlias(Color(0xFF006400), <String>[
      'dark green',
      'forest green',
      'اخضر غامق',
      'اخضر داكن',
    ]),
    _ColorAlias(Color(0xFF50C878), <String>[
      'emerald',
      'emerald green',
      'زمردي',
      'اخضر زمردي',
    ]),
    _ColorAlias(Color(0xFF32CD32), <String>[
      'lime',
      'lime green',
      'ليموني',
      'اخضر ليموني',
    ]),
    _ColorAlias(Color(0xFF98FB98), <String>[
      'light green',
      'pale green',
      'اخضر فاتح',
    ]),
    _ColorAlias(Color(0xFF98FF98), <String>[
      'mint',
      'mint green',
      'نعناعي',
      'منت',
      'اخضر نعناعي',
    ]),
    _ColorAlias(Color(0xFF00FFFF), <String>[
      'cyan',
      'aqua',
      'سماوي',
      'ازرق سماوي',
      'اكوا',
    ]),
    _ColorAlias(Color(0xFF40E0D0), <String>[
      'turquoise',
      'فيروزي',
      'تركواز',
      'تركوازي',
      'توركواز',
    ]),
    _ColorAlias(Color(0xFF008080), <String>[
      'teal',
      'blue green',
      'بترولي',
      'اخضر مزرق',
    ]),
    _ColorAlias(Color(0xFF0000FF), <String>[
      'blue',
      'true blue',
      'blu',
      'ازرق',
      'أزرق',
    ]),
    _ColorAlias(Color(0xFFADD8E6), <String>[
      'light blue',
      'baby blue',
      'sky blue',
      'ازرق فاتح',
      'بيبي بلو',
      'سماوي فاتح',
    ]),
    _ColorAlias(Color(0xFF4169E1), <String>['royal blue', 'ازرق ملكي', 'ملكي']),
    _ColorAlias(Color(0xFF00008B), <String>[
      'dark blue',
      'deep blue',
      'ازرق غامق',
      'ازرق داكن',
    ]),
    _ColorAlias(Color(0xFF000080), <String>[
      'navy',
      'navy blue',
      'كحلي',
      'ازرق كحلي',
    ]),
    _ColorAlias(Color(0xFF1E90FF), <String>[
      'dodger blue',
      'electric blue',
      'ازرق كهربائي',
    ]),
    _ColorAlias(Color(0xFF4B0082), <String>['indigo', 'نيلي', 'ازرق نيلي']),
    _ColorAlias(Color(0xFF800080), <String>[
      'purple',
      'بنفسجي',
      'ارجواني',
      'أرجواني',
    ]),
    _ColorAlias(Color(0xFFEE82EE), <String>['violet', 'بنفسجي فاتح', 'فيوليت']),
    _ColorAlias(Color(0xFFE6E6FA), <String>['lavender', 'لافندر', 'خزامي']),
    _ColorAlias(Color(0xFFC8A2C8), <String>['lilac', 'ليلكي', 'ليلاك']),
    _ColorAlias(Color(0xFFE0B0FF), <String>['mauve', 'موف', 'موفي']),
    _ColorAlias(Color(0xFF673147), <String>['plum', 'برقوقي', 'خوخي غامق']),
    _ColorAlias(Color(0xFFFF00FF), <String>[
      'magenta',
      'fuchsia',
      'فوشيا',
      'ماجنتا',
    ]),
    _ColorAlias(Color(0xFFFFC0CB), <String>[
      'pink',
      'وردي',
      'زهري',
      'زهري فاتح',
    ]),
    _ColorAlias(Color(0xFFFF69B4), <String>[
      'hot pink',
      'deep pink',
      'وردي فاقع',
      'زهري فاقع',
    ]),
    _ColorAlias(Color(0xFFFFB7C5), <String>[
      'blush',
      'blush pink',
      'وردي بودري',
      'زهري بودري',
      'بودري',
    ]),
    _ColorAlias(Color(0xFFA52A2A), <String>['brown', 'brn', 'بني', 'بنى']),
    _ColorAlias(Color(0xFF654321), <String>[
      'dark brown',
      'chocolate',
      'espresso',
      'بني غامق',
      'شوكولا',
      'شوكولاته',
      'اسبريسو',
    ]),
    _ColorAlias(Color(0xFFD2691E), <String>[
      'light brown',
      'caramel',
      'cinnamon',
      'بني فاتح',
      'كراميل',
      'قرفي',
    ]),
    _ColorAlias(Color(0xFF800020), <String>[
      'oxblood',
      'دم الغزال',
      'احمر دموي',
    ]),
    _ColorAlias(Color(0xFFB0E0E6), <String>['powder blue', 'ازرق بودري']),
    _ColorAlias(Color(0xFF00BFFF), <String>['deep sky blue', 'سماوي غامق']),
    _ColorAlias(Color(0xFFF0E68C), <String>[
      'light khaki',
      'كاكي فاتح',
      'خاكي فاتح',
    ]),
    _ColorAlias(Color(0xFFFFFAFA), <String>['snow white', 'ابيض ثلجي', 'ثلجي']),
  ];
}

class _ColorAlias {
  final Color color;
  final List<String> aliases;

  const _ColorAlias(this.color, this.aliases);
}



