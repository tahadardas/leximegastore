import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/navigation/scroll_position_store.dart';

void main() {
  test('restores the last valid catalogue scroll offset', () {
    final store = ScrollPositionStore();

    store.save('home', 1842.5);

    expect(store.read('home'), 1842.5);
  });

  test('ignores invalid offsets and evicts the least recently used entry', () {
    final store = ScrollPositionStore(maxEntries: 2);

    store.save('home', 100);
    store.save('category:1', 200);
    expect(store.read('home'), 100);

    store.save('category:2', 300);
    store.save('invalid', double.nan);

    expect(store.read('category:1'), isNull);
    expect(store.read('home'), 100);
    expect(store.read('category:2'), 300);
    expect(store.read('invalid'), isNull);
  });
}
