import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/cache/cache_value_normalizer.dart';

void main() {
  test('normalizes and detaches nested JSON-compatible payloads', () {
    final nested = <String, dynamic>{
      'name': 'منتج',
      'prices': <int>[10, 20],
    };
    final input = <String, dynamic>{
      'items': <dynamic>[nested],
      'active': true,
      'count': 1,
    };

    final normalized = CacheValueNormalizer.normalizeMap(input);
    nested['name'] = 'changed';
    (nested['prices'] as List<int>).add(30);

    final item = (normalized['items'] as List).single as Map<String, dynamic>;
    expect(item['name'], 'منتج');
    expect(item['prices'], <int>[10, 20]);
    expect(normalized['active'], true);
  });

  test('rejects non-string map keys like JSON encoding did', () {
    expect(
      () => CacheValueNormalizer.normalize(<dynamic, dynamic>{1: 'invalid'}),
      throwsFormatException,
    );
  });
}
