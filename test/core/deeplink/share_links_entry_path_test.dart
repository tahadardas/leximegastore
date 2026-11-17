import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/deeplink/share_links.dart';

void main() {
  test('entryPath is absolute so go_router can match /s/:type/:id', () {
    expect(ShareLinks.entryPath(type: 'p', id: '41066'), '/s/p/41066');
  });

  test('entryPath keeps unsafe characters encoded inside one segment', () {
    expect(ShareLinks.entryPath(type: 'p', id: 'a b/c'), '/s/p/a%20b%2Fc');
  });

  test('round trip: shared URL parses and re-enters the same path', () {
    final uri = Uri.parse('https://leximega.store/s/p/41066');
    final target = ShareLinks.parseUri(uri)!;
    expect(ShareLinks.entryPath(type: target.type, id: target.id),
        '/s/p/41066');
  });
}
