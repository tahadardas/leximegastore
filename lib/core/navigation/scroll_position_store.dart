import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final scrollPositionStoreProvider = Provider<ScrollPositionStore>((ref) {
  return ScrollPositionStore();
});

/// Small in-memory LRU store for catalogue scroll positions.
///
/// Navigator routes can be rebuilt after authentication or deep-link state
/// changes. Keeping the offset outside the page state makes returning from a
/// product page deterministic without persisting UI state to disk.
class ScrollPositionStore {
  ScrollPositionStore({this.maxEntries = 24})
    : assert(maxEntries > 0, 'maxEntries must be positive');

  final int maxEntries;
  final LinkedHashMap<String, double> _positions =
      LinkedHashMap<String, double>();

  double? read(String key) {
    final normalizedKey = key.trim();
    if (normalizedKey.isEmpty) {
      return null;
    }

    final value = _positions.remove(normalizedKey);
    if (value != null) {
      _positions[normalizedKey] = value;
    }
    return value;
  }

  void save(String key, double offset) {
    final normalizedKey = key.trim();
    if (normalizedKey.isEmpty || !offset.isFinite || offset < 0) {
      return;
    }

    _positions
      ..remove(normalizedKey)
      ..[normalizedKey] = offset;

    while (_positions.length > maxEntries) {
      _positions.remove(_positions.keys.first);
    }
  }

  void remove(String key) {
    _positions.remove(key.trim());
  }
}
