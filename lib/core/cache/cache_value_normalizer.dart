/// Converts JSON-compatible values into detached maps/lists that Hive can
/// persist without the cost of a JSON encode/decode round trip.
abstract final class CacheValueNormalizer {
  static Map<String, dynamic> normalizeMap(Map<String, dynamic> value) {
    return value.map((key, item) => MapEntry(key, normalize(item)));
  }

  static dynamic normalize(dynamic value) {
    if (value == null || value is String || value is num || value is bool) {
      return value;
    }

    if (value is List) {
      return value.map<dynamic>(normalize).toList(growable: false);
    }

    if (value is Map) {
      final output = <String, dynamic>{};
      for (final entry in value.entries) {
        final key = entry.key;
        if (key is! String) {
          throw FormatException(
            'Cache payload map keys must be strings: ${key.runtimeType}',
          );
        }
        output[key] = normalize(entry.value);
      }
      return output;
    }

    throw FormatException(
      'Unsupported cache payload value: ${value.runtimeType}',
    );
  }
}
