import 'package:flutter_test/flutter_test.dart';

dynamic extractData(dynamic json) {
  if (json is Map && json.containsKey('data')) return json['data'];
  return json;
}

void extractDataTests() {
  group('extractData', () {
    test('returns data from wrapped response', () {
      final result = extractData({
        'data': {'id': 1},
      });
      expect(result, {'id': 1});
    });

    test('returns json itself when no data key', () {
      final input = {'id': 1};
      expect(extractData(input), input);
    });

    test('returns null when data is null', () {
      expect(extractData({'data': null}), isNull);
    });

    test('passes through non-map types', () {
      expect(extractData('string'), 'string');
      expect(extractData(42), 42);
    });
  });
}
