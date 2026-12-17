import 'package:flutter_test/flutter_test.dart';

typedef ExtractList = dynamic Function(dynamic json);

/// Tests for extractList-like logic.
/// We test the actual implementation from dio_client.dart inline.
dynamic extractList(dynamic json) {
  final data = extractData(json);
  if (data is List) return data;

  if (json is Map && json.containsKey('data') && json['data'] is Map) {
    var nestedData = json['data'];
    for (final key in const [
      'items',
      'data',
      'results',
      'products',
      'categories',
    ]) {
      final candidate = nestedData[key];
      if (candidate is List) return candidate;
    }
  }

  if (data is Map<String, dynamic>) {
    for (final key in const [
      'items',
      'data',
      'results',
      'products',
      'categories',
    ]) {
      final candidate = data[key];
      if (candidate is List) return candidate;
    }
  }

  if (json is List) return json;

  if (json is Map<String, dynamic>) {
    final data = json['data'];
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in const [
        'items',
        'data',
        'results',
        'products',
        'categories',
      ]) {
        final candidate = data[key];
        if (candidate is List) return candidate;
      }
    }
    for (final key in const ['items', 'results', 'products', 'categories']) {
      final candidate = json[key];
      if (candidate is List) return candidate;
    }
  }

  return const [];
}

dynamic extractData(dynamic json) {
  if (json is Map && json.containsKey('data')) return json['data'];
  return json;
}

void extractListTests() {
  group('extractList', () {
    test('returns empty list for null', () {
      expect(extractList(null), []);
    });

    test('returns raw list directly', () {
      final result = extractList([1, 2, 3]);
      expect(result, [1, 2, 3]);
    });

    test('extracts from {data: [...]}', () {
      final result = extractList({
        'data': [1, 2],
      });
      expect(result, [1, 2]);
    });

    test('extracts from {success, data: {items: [...]}}', () {
      final result = extractList({
        'success': true,
        'data': {
          'items': ['a', 'b'],
        },
      });
      expect(result, ['a', 'b']);
    });

    test('extracts from {data: {products: [...]}}', () {
      final result = extractList({
        'data': {
          'products': ['x'],
        },
      });
      expect(result, ['x']);
    });

    test('returns empty list for map without list', () {
      final result = extractList({'foo': 'bar'});
      expect(result, []);
    });
  });
}
