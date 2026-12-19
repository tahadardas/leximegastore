import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> extractMap(dynamic json) {
  final data = extractData(json);
  if (data is Map) {
    return Map<String, dynamic>.from(
      data.map((key, value) => MapEntry(key.toString(), value)),
    );
  }
  return const {};
}

dynamic extractData(dynamic json) {
  if (json is Map && json.containsKey('data')) return json['data'];
  return json;
}

void extractMapTests() {
  group('extractMap', () {
    test('returns empty map for null', () {
      expect(extractMap(null), {});
    });

    test('extracts from {data: {key: val}}', () {
      final result = extractMap({
        'data': {'name': 'test'},
      });
      expect(result, {'name': 'test'});
    });

    test('returns raw map when no data key', () {
      final result = extractMap({'key': 'value'});
      expect(result, {'key': 'value'});
    });

    test('returns empty map for list input', () {
      expect(extractMap([1, 2, 3]), {});
    });
  });
}
